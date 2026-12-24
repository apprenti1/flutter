"""Appareil qui reçoit les notifications push (jeton FCM)."""
from typing import Literal

from fastapi import HTTPException
from pydantic import BaseModel


class DeviceRegister(BaseModel):
    """Corps de PUT /me/devices/{token}."""
    platform: Literal["android", "ios", "web"] = "android"


def check_token(token: str) -> str:
    """Un jeton FCM fait environ 160 caractères ; il sert d'id de document Firestore."""
    token = token.strip()
    if not 20 <= len(token) <= 4096 or "/" in token or token in (".", ".."):
        raise HTTPException(status_code=422, detail="Jeton d'appareil invalide")
    return token
