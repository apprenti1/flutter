"""Profil de l'utilisateur connecté : création à l'inscription et pseudo."""
from fastapi import APIRouter, HTTPException, Response

from auth import Member
from entities.user import HandleUpdate, ProfileInit
from repositories import user_repository

router = APIRouter(prefix="/me", tags=["Profil"])


@router.post("/profile", status_code=201)
def init_profile(user: Member, profile: ProfileInit, response: Response) -> dict:
    """Crée users/{uid} avec un pseudo unique généré depuis le nom (décision 24).
    Idempotent : 200 avec les valeurs existantes si le profil est déjà complet."""
    created, data = user_repository.init_profile(
        user.uid, profile.display_name, user.picture or "", profile.language, profile.theme_mode,
    )
    if not created:
        response.status_code = 200
    return {"uid": user.uid, "handle": data["handle"]}


@router.put("/handle")
def change_handle(user: Member, body: HandleUpdate) -> dict:
    """PROF-14 : pseudo unique, l'ancien est libéré."""
    if user_repository.find_by_id(user.uid) is None:
        raise HTTPException(status_code=404, detail="Profil introuvable : appelez d'abord POST /me/profile")
    if not user_repository.change_handle(user.uid, body.handle):
        raise HTTPException(status_code=409, detail="Ce pseudo est déjà pris")
    return {"handle": body.handle}
