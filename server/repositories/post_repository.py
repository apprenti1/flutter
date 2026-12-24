"""Accès Firestore pour les posts et leurs J'aime.

Collections : posts/{postId} (avec le champ spotId) et posts/{postId}/likes/{uid}.
Les commentaires sont dans comment_repository.
"""
from firebase_admin import firestore
from google.api_core.exceptions import AlreadyExists

import storage
from firebase import db

posts = db.collection("posts")


def find_by_id(post_id: str) -> dict | None:
    snapshot = posts.document(post_id).get()
    return {**snapshot.to_dict(), "id": snapshot.id} if snapshot.exists else None


def create(post_id: str, data: dict) -> bool:
    """Crée le post. Retourne False s'il existait déjà (renvoi après une synchro hors-ligne)."""
    try:
        posts.document(post_id).create({**data, "createdAt": firestore.SERVER_TIMESTAMP})
        return True
    except AlreadyExists:
        return False


def update(post_id: str, data: dict) -> None:
    posts.document(post_id).update(data)


def of_spot(spot_id: str) -> list[dict]:
    """Tous les posts d'un spot, masqués compris."""
    return [{**doc.to_dict(), "id": doc.id} for doc in posts.where("spotId", "==", spot_id).stream()]


def media_urls(post: dict) -> list[str]:
    """URLs des fichiers du post (médias et posters) qui appartiennent à son auteur."""
    urls = [url for media in post.get("media", []) for url in (media.get("url"), media.get("posterUrl")) if url]
    return [url for url in urls if storage.is_owned_by(url, post["authorId"])]


def delete(post: dict) -> None:
    """POST-07 et MEDIA-11 : supprime le post, ses J'aime, ses commentaires et ses fichiers."""
    db.recursive_delete(posts.document(post["id"]))
    storage.delete_photos(media_urls(post))


def set_hidden(post_id: str, hidden: bool, by: str | None) -> None:
    """Masque (by = uid du modérateur ou "auto") ou réaffiche un post."""
    posts.document(post_id).update({
        "hidden": hidden,
        "hiddenBy": by if hidden else None,
        "hiddenAt": firestore.SERVER_TIMESTAMP if hidden else None,
    })


def set_like(post_id: str, uid: str, liked: bool) -> tuple[bool, int] | None:
    """POST-09 : crée ou supprime posts/{id}/likes/{uid} et met likeCount à jour.

    Idempotent : aimer deux fois ne compte qu'une fois. Retourne (changé ?,
    nouveau likeCount), ou None si le post n'existe pas. Dans une transaction pour que
    deux J'aime simultanés ne faussent pas le compteur.
    """
    post_ref = posts.document(post_id)
    like_ref = post_ref.collection("likes").document(uid)

    @firestore.transactional
    def run(transaction):
        post = post_ref.get(transaction=transaction)
        if not post.exists:
            return None
        count = post.get("likeCount")
        already = like_ref.get(transaction=transaction).exists
        if liked and not already:
            transaction.set(like_ref, {"createdAt": firestore.SERVER_TIMESTAMP})
            count += 1
        elif not liked and already:
            transaction.delete(like_ref)
            count -= 1
        else:
            return False, count  # rien à changer
        transaction.update(post_ref, {"likeCount": count})
        return True, count

    return run(db.transaction())
