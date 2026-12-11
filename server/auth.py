"""Vérification du jeton JWT Firebase envoyé par l'app.

L'app envoie "Authorization: Bearer <idToken>". Une route qui déclare un
paramètre `user: User` n'est accessible qu'aux utilisateurs connectés.
"""
from dataclasses import dataclass
from typing import Annotated

from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from firebase_admin import auth as firebase_auth

import firebase  # noqa: F401  (initialise Firebase avant toute vérification)


@dataclass
class CurrentUser:
    uid: str
    name: str
    picture: str | None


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
