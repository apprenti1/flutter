"""Envoi des médias d'un post : photo (JPEG, PNG, WebP ≤ 5 Mo) ou vidéo MP4 (≤ 50 Mo, ≤ 60 s)."""
from typing import Annotated

from fastapi import APIRouter, Form, UploadFile

import storage
from auth import ActiveUser

router = APIRouter(prefix="/media", tags=["Médias"])


@router.post("", status_code=201)
def upload_media(
    user: ActiveUser,
    file: UploadFile,
    duration_sec: Annotated[float | None, Form(alias="durationSec")] = None,
) -> dict:
    """Retourne {url, type} et, pour une vidéo, durationSec (+ posterUrl, width, height si ffmpeg
    est installé sur le serveur ; sinon l'app envoie le poster comme une image)."""
    return storage.save_media(file, user.uid, duration_sec)
