"""Journal d'audit de la modération : auditLog/{id} (MOD-16, MOD-17).

Une ligne par action, jamais modifiée ni supprimée. Lisible par les modérateurs.
"""
from firebase_admin import firestore

from firebase import db

ACTIONS = ("approve_edit", "reject_edit", "hide_post", "unhide_post", "auto_hide_post", "delete_post",
           "delete_comment", "suspend_user", "reactivate_user", "merge_spots", "dismiss_report",
           "resolve_report", "edit_spot", "delete_spot", "change_role", "update_settings")


def log(actor_id: str, action: str, target_type: str, target_id: str, details: dict | None = None) -> None:
    if action not in ACTIONS:
        raise ValueError(f"action inconnue : {action}")
    db.collection("auditLog").add({
        "actorId": actor_id,  # uid, ou "system" pour le masquage automatique
        "action": action,
        "targetType": target_type,
        "targetId": target_id,
        "details": details or {},
        "createdAt": firestore.SERVER_TIMESTAMP,
    })
