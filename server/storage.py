"""Stockage des photos sur le disque du serveur (remplace Cloud Storage)."""
import uuid

from fastapi import HTTPException, UploadFile

from config import PUBLIC_URL, UPLOAD_DIR

MAX_SIZE = 5 * 1024 * 1024  # 5 Mo


def _extension(content: bytes) -> str | None:
    """Reconnaît le format grâce aux premiers octets du fichier, pas à son nom."""
    if content.startswith(b"\xff\xd8\xff"):
        return ".jpg"
    if content.startswith(b"\x89PNG"):
        return ".png"
    if content[:4] == b"RIFF" and content[8:12] == b"WEBP":
        return ".webp"
    return None


def save_photo(file: UploadFile, owner_uid: str) -> str:
    """Enregistre la photo et retourne son URL publique.

    Le nom du fichier commence par l'uid de l'auteur ("<uid>_<uuid>.jpg") :
    on peut ainsi vérifier qu'un utilisateur n'utilise que ses propres photos.
    """
    content = file.file.read(MAX_SIZE + 1)
    if len(content) > MAX_SIZE:
        raise HTTPException(status_code=413, detail="Photo trop lourde (5 Mo maximum)")
    extension = _extension(content)
    if extension is None:
        raise HTTPException(status_code=415, detail="Format accepté : JPEG, PNG ou WebP")

    filename = f"{owner_uid}_{uuid.uuid4()}{extension}"
    (UPLOAD_DIR / filename).write_bytes(content)
    return f"{PUBLIC_URL}/uploads/{filename}"


def is_our_photo(url: str) -> bool:
    return url.startswith(f"{PUBLIC_URL}/uploads/")


def is_owned_by(url: str, uid: str) -> bool:
    return is_our_photo(url) and url.rsplit("/", 1)[-1].startswith(f"{uid}_")


def delete_photos(urls: list[str]) -> None:
    for url in urls:
        if is_our_photo(url):
            (UPLOAD_DIR / url.rsplit("/", 1)[-1]).unlink(missing_ok=True)
