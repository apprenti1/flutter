"""Entités du profil : création du profil, pseudo, rôle et suspension."""
import re
from enum import Enum
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator

HANDLE_PATTERN = re.compile(r"^[a-z0-9._]{3,30}$")


class Role(str, Enum):
    user = "user"
    moderator = "moderator"
    admin = "admin"


class ProfileInit(BaseModel):
    """Corps de POST /me/profile, appelé juste après l'inscription."""
    model_config = ConfigDict(str_strip_whitespace=True, populate_by_name=True)

    display_name: str = Field(min_length=1, max_length=50, alias="displayName")
    language: Literal["fr", "en"] = "fr"
    theme_mode: Literal["system", "light", "dark"] = Field(default="system", alias="themeMode")


class HandleUpdate(BaseModel):
    handle: str

    @field_validator("handle")
    @classmethod
    def normalize(cls, handle: str) -> str:
        """PROF-14 : trimé, minuscules, ^[a-z0-9._]{3,30}$."""
        handle = handle.strip().lower()
        if not HANDLE_PATTERN.match(handle):
            raise ValueError("pseudo invalide : 3 à 30 caractères parmi a-z, 0-9, point et _")
        return handle


class RoleUpdate(BaseModel):
    role: Role


class SuspendRequest(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)

    reason: str = Field(default="", max_length=500)
