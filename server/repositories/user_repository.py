"""Accès Firestore pour les profils et les pseudos.

Collections : users/{uid} et handles/{handle} (réservation d'un pseudo unique).
Le propriétaire écrit lui-même ses champs éditables (displayName, bio…) ; l'API
écrit les champs protégés : handle, role, status, suspended* et compteurs.
"""
import re
import unicodedata

from firebase_admin import firestore
from google.api_core.exceptions import AlreadyExists

from firebase import db

users = db.collection("users")
handles = db.collection("handles")


def find_by_id(uid: str) -> dict | None:
    snapshot = users.document(uid).get()
    return snapshot.to_dict() if snapshot.exists else None


def find_uid_by_handle(handle: str) -> str | None:
    snapshot = handles.document(handle.lower()).get()
    return snapshot.get("uid") if snapshot.exists else None


def uids_for_handles(handle_list: list[str], exclude: str) -> list[str]:
    """POST-13 : uid des pseudos qui existent (sans soi-même, 10 au plus). Les autres restent du texte."""
    uids = []
    for handle in handle_list:
        uid = find_uid_by_handle(handle)
        if uid and uid != exclude and uid not in uids:
            uids.append(uid)
    return uids[:10]


def handle_base(display_name: str) -> str:
    """Pseudo proposé à partir du nom (décision 24) : "Léa Martin" -> "lea.martin"."""
    text = unicodedata.normalize("NFKD", display_name).encode("ascii", "ignore").decode().lower()
    text = re.sub(r"[^a-z0-9._]+", ".", text)
    text = re.sub(r"\.{2,}", ".", text).strip("._")
    if len(text) < 3:
        text = f"{text}.user" if text else "user"
    return text[:26]


def _reserve_free_handle(uid: str, display_name: str) -> str:
    """Réserve le premier pseudo libre : lea.martin, lea.martin2, lea.martin3…"""
    base = handle_base(display_name)
    for number in range(1, 1000):
        candidate = base if number == 1 else f"{base}{number}"
        try:
            handles.document(candidate).create({"uid": uid})
            return candidate
        except AlreadyExists:
            continue
    raise RuntimeError("aucun pseudo libre")


def init_profile(uid: str, display_name: str, avatar_url: str, language: str, theme_mode: str) -> tuple[bool, dict]:
    """Crée le profil à l'inscription. Retourne (créé ?, profil).

    Idempotent : un profil qui a déjà un pseudo n'est pas réécrit. Un profil
    créé par l'app sans les champs protégés est complété.
    """
    existing = find_by_id(uid)
    if existing is not None and existing.get("handle"):
        return False, existing

    defaults = {
        "displayName": display_name,
        "bio": "",
        "avatarUrl": avatar_url,
        "language": language,
        "themeMode": theme_mode,
        "createdAt": firestore.SERVER_TIMESTAMP,
    }
    protected = {
        "handle": _reserve_free_handle(uid, (existing or {}).get("displayName") or display_name),
        "role": "user",
        "status": "active",
        "postCount": 0,
        "spotCount": 0,
        "followerCount": 0,
        "followingCount": 0,
    }
    # On garde les champs éditables déjà écrits par l'app
    data = {**defaults, **(existing or {}), **protected}
    users.document(uid).set(data)
    return True, data


def change_handle(uid: str, new_handle: str) -> bool:
    """PROF-14 : réserve le nouveau pseudo et libère l'ancien dans une transaction.
    Retourne False si le pseudo est déjà pris par quelqu'un d'autre."""
    user_ref = users.document(uid)
    new_ref = handles.document(new_handle)

    @firestore.transactional
    def run(transaction):
        taken = new_ref.get(transaction=transaction)
        if taken.exists and taken.get("uid") != uid:
            return False
        profile = user_ref.get(transaction=transaction)
        old_handle = profile.get("handle") if profile.exists else None
        if old_handle and old_handle != new_handle:
            transaction.delete(handles.document(old_handle))
        transaction.set(new_ref, {"uid": uid})
        transaction.set(user_ref, {"handle": new_handle}, merge=True)
        return True

    return run(db.transaction())


def update(uid: str, data: dict) -> None:
    users.document(uid).update(data)


def count_admins() -> int:
    return users.where("role", "==", "admin").count().get()[0][0].value


def refresh_counters(uid: str) -> None:
    """PROF-17 : postCount (posts visibles) et spotCount recalculés à partir des données."""
    if not users.document(uid).get().exists:
        return
    posts = db.collection("posts").where("authorId", "==", uid).where("hidden", "==", False)
    spots = db.collection("spots").where("authorId", "==", uid).where("status", "==", "active")
    users.document(uid).update({
        "postCount": posts.count().get()[0][0].value,
        "spotCount": spots.count().get()[0][0].value,
    })
