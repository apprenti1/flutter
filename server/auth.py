"""Vérification du jeton JWT Firebase envoyé par l'app, puis du rôle et du statut.

L'app envoie "Authorization: Bearer <idToken>". Selon le type déclaré par une
route, l'utilisateur doit être :
- `User`       : connecté (jeton valide) ;
- `Member`     : connecté, avec son profil Firestore chargé (rôle, statut, pseudo) ;
- `ActiveUser` : connecté et NON suspendu : toute écriture de contenu (décision 15) ;
- `Moderator`  : actif et de rôle moderator ou admin ;
- `Admin`      : actif et de rôle admin.

Le rôle et le statut sont lus dans users/{uid} à chaque requête (décision 23 :
pas de custom claim), donc une suspension ou un changement de rôle est immédiat.
"""
from dataclasses import dataclass
from typing import Annotated

from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from firebase_admin import auth as firebase_auth

import firebase  # noqa: F401  (initialise Firebase avant toute vérification)
from errors import forbidden
from repositories import user_repository

MODERATOR_ROLES = ("moderator", "admin")


@dataclass
class CurrentUser:
    uid: str
    name: str
    picture: str | None
    role: str = "user"
    status: str = "active"
    handle: str | None = None

    @property
    def is_moderator(self) -> bool:
        return self.role in MODERATOR_ROLES


def get_current_user(
    credentials: Annotated[HTTPAuthorizationCredentials, Depends(HTTPBearer())],
) -> CurrentUser:
    try:
        token = firebase_auth.verify_id_token(credentials.credentials)
    except Exception:
        raise HTTPException(status_code=401, detail="Jeton invalide ou expiré")
    return CurrentUser(
        uid=token["uid"],
        name=token.get("name") or token.get("email") or "Anonyme",
        picture=token.get("picture"),
    )


User = Annotated[CurrentUser, Depends(get_current_user)]


def get_member(user: User) -> CurrentUser:
    """Complète l'utilisateur avec son profil : nom affiché, avatar, rôle, statut."""
    profile = user_repository.find_by_id(user.uid)
    if profile is not None:
        user.name = profile.get("displayName") or user.name
        user.picture = profile.get("avatarUrl") or user.picture
        user.role = profile.get("role", "user")
        user.status = profile.get("status", "active")
        user.handle = profile.get("handle")
    return user


Member = Annotated[CurrentUser, Depends(get_member)]


def get_active_user(user: Member) -> CurrentUser:
    if user.status == "suspended":
        raise forbidden("Compte suspendu", "suspended")
    return user


ActiveUser = Annotated[CurrentUser, Depends(get_active_user)]


def get_moderator(user: ActiveUser) -> CurrentUser:
    if not user.is_moderator:
        raise forbidden("Réservé aux modérateurs", "forbidden_role")
    return user


Moderator = Annotated[CurrentUser, Depends(get_moderator)]


def get_admin(user: ActiveUser) -> CurrentUser:
    if user.role != "admin":
        raise forbidden("Réservé aux administrateurs", "forbidden_role")
    return user


Admin = Annotated[CurrentUser, Depends(get_admin)]
