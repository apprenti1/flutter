"""Accès Firestore pour les commentaires.

v2 : posts/{postId}/comments/{commentId} (fonctions *_on_post).
v1 : spots/{spotId}/comments/{commentId} (conservé pour ne pas casser l'ancienne app).
Le compteur commentCount est mis à jour dans le même lot d'écriture.
"""
from firebase_admin import firestore

from firebase import db

spots = db.collection("spots")
posts = db.collection("posts")


def _find(parent_ref, comment_id: str) -> dict | None:
    snapshot = parent_ref.collection("comments").document(comment_id).get()
    return {**snapshot.to_dict(), "id": snapshot.id} if snapshot.exists else None


def _create(parent_ref, data: dict) -> str:
    comment_ref = parent_ref.collection("comments").document()
    batch = db.batch()
    batch.set(comment_ref, {**data, "createdAt": firestore.SERVER_TIMESTAMP})
    batch.update(parent_ref, {"commentCount": firestore.Increment(1)})
    batch.commit()
    return comment_ref.id


def _delete(parent_ref, comment_id: str) -> None:
    batch = db.batch()
    batch.delete(parent_ref.collection("comments").document(comment_id))
    batch.update(parent_ref, {"commentCount": firestore.Increment(-1)})
    batch.commit()


# ---------- v2 : commentaires d'un post ----------

def find_on_post(post_id: str, comment_id: str) -> dict | None:
    return _find(posts.document(post_id), comment_id)


def create_on_post(post_id: str, data: dict) -> str:
    return _create(posts.document(post_id), data)


def delete_on_post(post_id: str, comment_id: str) -> None:
    _delete(posts.document(post_id), comment_id)


# ---------- v1 : commentaires d'un spot ----------

def find_by_id(spot_id: str, comment_id: str) -> dict | None:
    return _find(spots.document(spot_id), comment_id)


def create(spot_id: str, data: dict) -> str:
    return _create(spots.document(spot_id), data)


def delete(spot_id: str, comment_id: str) -> None:
    _delete(spots.document(spot_id), comment_id)
