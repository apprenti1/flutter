"""Création des notifications : users/{destinataire}/notifications/{id}.

Seule l'API crée les notifications (NOTIF-02) ; le destinataire ne peut que
passer `read` à true. Jamais de notification à soi-même (NOTIF-03).
"""
from firebase_admin import firestore

import push
from firebase import db

TYPES = ("like", "comment", "follow", "rating", "mention", "edit_approved", "edit_rejected", "report_resolved")


def notify(recipient: str, type: str, actor_id: str | None, notif_id: str | None = None, **fields) -> None:
    """Écrit une notification non lue.

    notif_id : id déterministe pour like et follow (NOTIF-05) : aimer, retirer
    puis aimer à nouveau remet la même notification à read = false.
    """
    if type not in TYPES:
        raise ValueError(f"type de notification inconnu : {type}")
    if not recipient or recipient == actor_id:
        return
    collection = db.collection("users").document(recipient).collection("notifications")
    ref = collection.document(notif_id) if notif_id else collection.document()
    ref.set({
        "type": type,
        "actorId": actor_id,
        "postId": fields.get("post_id"),
        "spotId": fields.get("spot_id"),
        "text": fields.get("text"),
        "value": fields.get("value"),
        "read": False,
        "createdAt": firestore.SERVER_TIMESTAMP,
    })
    # Notification push sur les téléphones du destinataire (push.py, jamais bloquant)
    push.push_notification(recipient, type, actor_id, **fields)


def notify_mentions(handles_uids: list[str], actor_id: str, post_id: str, text: str) -> None:
    for uid in handles_uids:
        notify(uid, "mention", actor_id, post_id=post_id, text=text[:100])
