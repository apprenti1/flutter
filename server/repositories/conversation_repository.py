"""Accès Firestore pour la messagerie.

Collections : conversations/{convId} et conversations/{convId}/messages/{msgId}.
Une conversation à deux a l'id "dm_<uidMin>_<uidMax>" : la même paire de
personnes retrouve toujours la même conversation (MSG-01).
"""
from firebase_admin import firestore
from google.api_core.exceptions import AlreadyExists

from firebase import db

conversations = db.collection("conversations")


def dm_id(uid_a: str, uid_b: str) -> str:
    first, second = sorted([uid_a, uid_b])
    return f"dm_{first}_{second}"


def find_by_id(conversation_id: str) -> dict | None:
    snapshot = conversations.document(conversation_id).get()
    return {**snapshot.to_dict(), "id": snapshot.id} if snapshot.exists else None


def create(conversation_id: str | None, data: dict) -> tuple[str, bool]:
    """Crée la conversation. Retourne (id, créée ?) ; un 1-à-1 existant n'est pas recréé."""
    ref = conversations.document(conversation_id) if conversation_id else conversations.document()
    try:
        ref.create({**data, "lastMessage": None, "lastReadAt": {},
                    "createdAt": firestore.SERVER_TIMESTAMP, "updatedAt": firestore.SERVER_TIMESTAMP})
        return ref.id, True
    except AlreadyExists:
        return ref.id, False


def add_message(conversation_id: str, sender: str, content: dict, preview: str) -> str:
    """MSG-05 : le message, lastMessage et updatedAt dans le même lot.
    L'expéditeur a forcément lu la conversation : son lastReadAt avance aussi."""
    conversation_ref = conversations.document(conversation_id)
    message_ref = conversation_ref.collection("messages").document()
    batch = db.batch()
    batch.set(message_ref, {**content, "from": sender, "createdAt": firestore.SERVER_TIMESTAMP})
    batch.update(conversation_ref, {
        "lastMessage": {"preview": preview, "from": sender, "createdAt": firestore.SERVER_TIMESTAMP},
        "updatedAt": firestore.SERVER_TIMESTAMP,
        f"lastReadAt.`{sender}`": firestore.SERVER_TIMESTAMP,
    })
    batch.commit()
    return message_ref.id


def mark_read(conversation_id: str, uid: str) -> None:
    conversations.document(conversation_id).update({f"lastReadAt.`{uid}`": firestore.SERVER_TIMESTAMP})


def leave(conversation_id: str, uid: str) -> None:
    """Décision 25 : on peut quitter un groupe. Le dernier qui part supprime la conversation."""
    conversation_ref = conversations.document(conversation_id)
    participants = [p for p in conversation_ref.get().get("participants") if p != uid]
    if not participants:
        db.recursive_delete(conversation_ref)
        return
    conversation_ref.update({
        "participants": participants,
        f"lastReadAt.`{uid}`": firestore.DELETE_FIELD,
        "updatedAt": firestore.SERVER_TIMESTAMP,
    })
