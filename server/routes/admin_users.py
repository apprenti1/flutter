"""Back-office : utilisateurs (suspension, rôle), réglages et tableau de bord."""
from fastapi import APIRouter, HTTPException
from firebase_admin import firestore

from auth import Admin, Moderator
from entities.moderation import ModerationSettings
from entities.user import RoleUpdate, SuspendRequest
from errors import forbidden, not_found
from repositories import audit_repository, report_repository, settings_repository, stats_repository, user_repository

router = APIRouter(prefix="/admin", tags=["Back-office : utilisateurs et réglages"])


def _target_user(user, uid: str) -> dict:
    """MOD-14 : personne ne se suspend soi-même ; un modérateur ne touche ni un modérateur ni un admin."""
    target = user_repository.find_by_id(uid)
    if target is None:
        raise not_found("Utilisateur")
    if uid == user.uid:
        raise HTTPException(status_code=422, detail="Vous ne pouvez pas vous suspendre vous-même")
    if user.role != "admin" and target.get("role", "user") != "user":
        raise forbidden("Un modérateur ne peut pas suspendre un modérateur ou un admin", "forbidden_role")
    return target


@router.post("/users/{uid}/suspend")
def suspend_user(user: Moderator, uid: str, body: SuspendRequest) -> dict:
    _target_user(user, uid)
    user_repository.update(uid, {
        "status": "suspended", "suspendedAt": firestore.SERVER_TIMESTAMP, "suspendedReason": body.reason,
    })
    report_repository.close_and_notify("user", uid, "resolved", user.uid, "suspend_user")
    audit_repository.log(user.uid, "suspend_user", "user", uid, {"reason": body.reason})
    return {"uid": uid, "status": "suspended"}


@router.post("/users/{uid}/reactivate")
def reactivate_user(user: Moderator, uid: str) -> dict:
    _target_user(user, uid)
    user_repository.update(uid, {"status": "active", "suspendedAt": None, "suspendedReason": None})
    audit_repository.log(user.uid, "reactivate_user", "user", uid)
    return {"uid": uid, "status": "active"}


@router.put("/users/{uid}/role")
def change_role(user: Admin, uid: str, body: RoleUpdate) -> dict:
    """ROLE-04 : seul un admin change un rôle ; on garde toujours au moins un admin."""
    target = user_repository.find_by_id(uid)
    if target is None:
        raise not_found("Utilisateur")
    old_role, new_role = target.get("role", "user"), body.role.value
    if old_role == "admin" and new_role != "admin" and user_repository.count_admins() <= 1:
        raise HTTPException(status_code=409, detail="Il faut garder au moins un admin")
    user_repository.update(uid, {"role": new_role})
    audit_repository.log(user.uid, "change_role", "user", uid, {"from": old_role, "to": new_role})
    return {"uid": uid, "role": new_role}


@router.put("/settings/moderation")
def update_settings(user: Admin, body: ModerationSettings) -> dict:
    """MOD-18 : seuil de masquage automatique (0 = désactivé)."""
    settings_repository.set_auto_hide_threshold(body.auto_hide_threshold)
    audit_repository.log(user.uid, "update_settings", "settings", "moderation",
                         {"autoHideThreshold": body.auto_hide_threshold})
    return {"autoHideThreshold": body.auto_hide_threshold}


@router.get("/stats")
def stats(user: Moderator) -> dict:
    """BO-02 à BO-04 : indicateurs, activité des 14 derniers jours et top des spots."""
    return stats_repository.stats()
