"""Profil de l'utilisateur connecté : création à l'inscription, pseudo et appareils (push)."""
from fastapi import APIRouter, HTTPException, Response

from auth import Member
import push
from entities.device import DeviceRegister, check_token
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


@router.put("/devices/{token}", status_code=204)
def register_device(user: Member, token: str, body: DeviceRegister) -> None:
    """Enregistre le jeton FCM d'un appareil (users/{uid}/devices/{token}).
    Idempotent : l'app le rappelle à chaque connexion et quand FCM change le jeton."""
    push.register_device(user.uid, check_token(token), body.platform)


@router.delete("/devices/{token}", status_code=204)
def unregister_device(user: Member, token: str) -> None:
    """À la déconnexion ou quand l'utilisateur coupe les notifications push."""
    push.unregister_device(user.uid, check_token(token))
