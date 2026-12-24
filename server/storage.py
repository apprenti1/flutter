"""Stockage des photos et vidéos sur le disque du serveur (remplace Cloud Storage).

Le nom d'un fichier commence par l'uid de son auteur ("<uid>_<uuid>.jpg") : on
peut ainsi vérifier qu'un utilisateur n'utilise que ses propres médias.
"""
import json
import shutil
import subprocess
import uuid

from fastapi import HTTPException, UploadFile

from config import PUBLIC_URL, UPLOAD_DIR

MAX_SIZE = 5 * 1024 * 1024  # 5 Mo : une photo
MAX_VIDEO_SIZE = 50 * 1024 * 1024  # 50 Mo : une vidéo
MAX_VIDEO_SECONDS = 60

IMAGE_EXTENSIONS = (".jpg", ".png", ".webp")
VIDEO_EXTENSIONS = (".mp4",)


def _extension(content: bytes) -> str | None:
    """Reconnaît le format grâce aux premiers octets du fichier, pas à son nom."""
    if content.startswith(b"\xff\xd8\xff"):
        return ".jpg"
    if content.startswith(b"\x89PNG"):
        return ".png"
    if content[:4] == b"RIFF" and content[8:12] == b"WEBP":
        return ".webp"
    # MP4 : "ftyp" aux octets 4 à 7. "qt  " = QuickTime (.mov), refusé (décision 11)
    if content[4:8] == b"ftyp" and content[8:12] != b"qt  ":
        return ".mp4"
    return None


def media_type(url: str) -> str | None:
    """"image" ou "video" selon l'extension de l'URL."""
    if url.endswith(IMAGE_EXTENSIONS):
        return "image"
    if url.endswith(VIDEO_EXTENSIONS):
        return "video"
    return None


def save_photo(file: UploadFile, owner_uid: str) -> str:
    """Enregistre une photo (avatar) et retourne son URL publique."""
    content = file.file.read(MAX_SIZE + 1)
    if len(content) > MAX_SIZE:
        raise HTTPException(status_code=413, detail="Photo trop lourde (5 Mo maximum)")
    extension = _extension(content)
    if extension not in IMAGE_EXTENSIONS:
        raise HTTPException(status_code=415, detail="Format accepté : JPEG, PNG ou WebP")

    filename = f"{owner_uid}_{uuid.uuid4()}{extension}"
    (UPLOAD_DIR / filename).write_bytes(content)
    return f"{PUBLIC_URL}/uploads/{filename}"


def save_media(file: UploadFile, owner_uid: str, client_duration: float | None) -> dict:
    """Enregistre une photo ou une vidéo MP4 d'un post (MEDIA-01 à MEDIA-03).

    Retourne {"url", "type"} et, pour une vidéo, "durationSec" et, si ffmpeg
    est installé, "posterUrl", "width" et "height".
    """
    content = file.file.read(MAX_VIDEO_SIZE + 1)
    if len(content) > MAX_VIDEO_SIZE:
        raise HTTPException(status_code=413, detail="Vidéo trop lourde (50 Mo maximum)")
    extension = _extension(content)
    if extension is None:
        raise HTTPException(status_code=415, detail="Format accepté : JPEG, PNG, WebP ou MP4")
    if extension in IMAGE_EXTENSIONS and len(content) > MAX_SIZE:
        raise HTTPException(status_code=413, detail="Photo trop lourde (5 Mo maximum)")

    name = f"{owner_uid}_{uuid.uuid4()}"
    path = UPLOAD_DIR / f"{name}{extension}"
    path.write_bytes(content)
    result = {"url": f"{PUBLIC_URL}/uploads/{path.name}", "type": media_type(path.name)}
    if result["type"] == "image":
        return result

    # Vidéo : durée mesurée par ffprobe s'il est installé, sinon valeur envoyée par l'app
    probe = _probe_video(path)
    duration = probe["durationSec"] if probe else client_duration
    if duration is None:
        path.unlink(missing_ok=True)
        raise HTTPException(status_code=422, detail="Durée de la vidéo inconnue (champ durationSec)")
    if duration <= 0 or duration > MAX_VIDEO_SECONDS:
        path.unlink(missing_ok=True)
        raise HTTPException(status_code=422, detail="Vidéo trop longue (60 s maximum)")
    result["durationSec"] = round(duration, 2)
    if probe:
        result["width"], result["height"] = probe["width"], probe["height"]
        poster = UPLOAD_DIR / f"{name}-poster.jpg"
        if _extract_poster(path, poster):
            result["posterUrl"] = f"{PUBLIC_URL}/uploads/{poster.name}"
    return result


def _probe_video(path) -> dict | None:
    """Durée et taille de la vidéo avec ffprobe, ou None si ffprobe n'est pas installé."""
    if shutil.which("ffprobe") is None:
        return None
    command = ["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries",
               "stream=width,height:format=duration", "-of", "json", str(path)]
    try:
        info = json.loads(subprocess.run(command, capture_output=True, timeout=20, check=True).stdout)
        stream = info["streams"][0]
        return {"durationSec": float(info["format"]["duration"]), "width": stream["width"], "height": stream["height"]}
    except Exception:
        path.unlink(missing_ok=True)
        raise HTTPException(status_code=415, detail="Vidéo illisible")


def _extract_poster(video, poster) -> bool:
    """Première image de la vidéo en JPEG, avec ffmpeg s'il est installé."""
    if shutil.which("ffmpeg") is None:
        return False
    command = ["ffmpeg", "-y", "-v", "error", "-i", str(video), "-frames:v", "1", "-q:v", "3", str(poster)]
    return subprocess.run(command, capture_output=True, timeout=30).returncode == 0 and poster.exists()


def is_our_photo(url: str) -> bool:
    return url.startswith(f"{PUBLIC_URL}/uploads/")


def is_owned_by(url: str, uid: str) -> bool:
    return is_our_photo(url) and url.rsplit("/", 1)[-1].startswith(f"{uid}_")


def delete_photos(urls: list[str]) -> None:
    for url in urls:
        if url and is_our_photo(url):
            (UPLOAD_DIR / url.rsplit("/", 1)[-1]).unlink(missing_ok=True)
