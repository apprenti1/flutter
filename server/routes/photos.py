"""Envoi de photos (spots, avatars). Retourne l'URL publique de la photo."""
from fastapi import APIRouter, UploadFile

import storage
from auth import User

router = APIRouter(prefix="/photos", tags=["Photos"])


@router.post("", status_code=201)
def upload_photo(user: User, file: UploadFile) -> dict:
    return {"url": storage.save_photo(file, user.uid)}
