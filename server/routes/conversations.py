"""Messagerie : conversations 1-à-1 et groupes, messages, lecture.

Les écritures passent par l'API (§3.20) ; l'app lit les conversations et les
messages directement dans Firestore, en temps réel.
"""
from fastapi import APIRouter, HTTPException, Response

from auth import ActiveUser, Member
from entities.conversation import ConversationCreate, MessageCreate
from errors import forbidden, not_found
import push
from repositories import conversation_repository, post_repository, spot_repository, user_repository

router = APIRouter(prefix="/conversations", tags=["Messagerie"])


def _find_as_participant(conversation_id: str, uid: str) -> dict:
    conversation = conversation_repository.find_by_id(conversation_id)
    if conversation is None:
        raise not_found("Conversation")
    if uid not in conversation["participants"]:
        raise forbidden("Vous ne participez pas à cette conversation", "not_participant")
    return conversation


@router.post("", status_code=201)
def create_conversation(user: ActiveUser, body: ConversationCreate, response: Response) -> dict:
    """MSG-01 : 2 personnes -> 1-à-1 (id dm_<uidMin>_<uidMax>, retrouvé s'il existe).
    MSG-02 : 3 à 20 personnes (créateur compris) -> groupe, avec un nom obligatoire."""
    participants = list(dict.fromkeys([user.uid, *body.participant_ids]))
    if len(participants) < 2:
        raise HTTPException(status_code=422, detail="Choisissez au moins une autre personne")
    if len(participants) > 20:
        raise HTTPException(status_code=422, detail="20 personnes au maximum dans un groupe")
    if any(user_repository.find_by_id(uid) is None for uid in participants):
        raise not_found("Utilisateur")

    if len(participants) == 2:
        conversation_id = conversation_repository.dm_id(*participants)
        data = {"participants": sorted(participants), "isGroup": False, "name": None, "createdBy": user.uid}
    else:
        if not body.name:
            raise HTTPException(status_code=422, detail="Un groupe doit avoir un nom")
        conversation_id = None  # id automatique
        data = {"participants": participants, "isGroup": True, "name": body.name, "createdBy": user.uid}
    conversation_id, created = conversation_repository.create(conversation_id, data)
    if not created:
        response.status_code = 200
    return {"id": conversation_id}


@router.post("/{conversation_id}/messages", status_code=201)
def send_message(user: ActiveUser, conversation_id: str, message: MessageCreate) -> dict:
    """MSG-03 à MSG-05 : texte, spot partagé ou post partagé."""
    conversation = _find_as_participant(conversation_id, user.uid)
    if message.text is not None:
        content, preview = {"text": message.text}, message.text[:80]
    elif message.spot_id is not None:
        spot = spot_repository.find_by_id(message.spot_id)
        if spot is None or spot.get("status") != "active":
            raise not_found("Spot")
        content, preview = {"spotId": message.spot_id}, "Spot partagé"
    else:
        post = post_repository.find_by_id(message.post_id)
        if post is None or post.get("hidden"):
            raise not_found("Post")
        content, preview = {"postId": message.post_id}, "Post partagé"
    message_id = conversation_repository.add_message(conversation_id, user.uid, content, preview)
    # Push aux autres participants (push.py, jamais bloquant)
    push.push_message(conversation, user.uid, content)
    return {"id": message_id}


@router.post("/{conversation_id}/read", status_code=204)
def mark_read(user: Member, conversation_id: str) -> None:
    """MSG-09 : lastReadAt[uid] = maintenant (sert aux non lus et au « Vu »)."""
    _find_as_participant(conversation_id, user.uid)
    conversation_repository.mark_read(conversation_id, user.uid)


@router.post("/{conversation_id}/leave", status_code=204)
def leave_group(user: Member, conversation_id: str) -> None:
    """Décision 25 : on peut quitter un groupe (pas une conversation à deux)."""
    conversation = _find_as_participant(conversation_id, user.uid)
    if not conversation.get("isGroup"):
        raise HTTPException(status_code=422, detail="On ne peut quitter qu'un groupe")
    conversation_repository.leave(conversation_id, user.uid)
