"""Abonnements entre utilisateurs (FOLLOW-01 à FOLLOW-03)."""
from fastapi import APIRouter, HTTPException

from auth import ActiveUser
from errors import not_found
from repositories import follow_repository, notification_repository, user_repository

router = APIRouter(prefix="/users", tags=["Abonnements"])


def _set_follow(user, uid: str, following: bool) -> dict:
    if uid == user.uid:
        raise HTTPException(status_code=422, detail="Vous ne pouvez pas vous suivre vous-même")
    if user_repository.find_by_id(uid) is None or user_repository.find_by_id(user.uid) is None:
        raise not_found("Utilisateur")
    changed, follower_count = follow_repository.set_follow(user.uid, uid, following)
    if changed and following:  # NOTIF-05 : id déterministe, pas de doublon
        notification_repository.notify(uid, "follow", user.uid, notif_id=f"follow_{user.uid}")
    return {"following": following, "followerCount": follower_count}


@router.put("/{uid}/follow")
def follow(user: ActiveUser, uid: str) -> dict:
    return _set_follow(user, uid, True)


@router.delete("/{uid}/follow")
def unfollow(user: ActiveUser, uid: str) -> dict:
    return _set_follow(user, uid, False)
