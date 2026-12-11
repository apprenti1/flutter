"""Accès Firestore pour les commentaires.

Collection : spots/{spotId}/comments/{commentId}
Le compteur commentCount du spot est mis à jour dans le même lot d'écriture.
"""
from firebase_admin import firestore

from firebase import db

spots = db.collection("spots")


def find_by_id(spot_id: str, comment_id: str) -> dict | None:
    snapshot = spots.document(spot_id).collection("comments").document(comment_id).get()
    return snapshot.to_dict() if snapshot.exists else None


def create(spot_id: str, data: dict) -> str:
    spot_ref = spots.document(spot_id)
    comment_ref = spot_ref.collection("comments").document()

    batch = db.batch()
    batch.set(comment_ref, {**data, "createdAt": firestore.SERVER_TIMESTAMP})
    batch.update(spot_ref, {"commentCount": firestore.Increment(1)})
    batch.commit()
    return comment_ref.id


def delete(spot_id: str, comment_id: str) -> None:
    spot_ref = spots.document(spot_id)

    batch = db.batch()
    batch.delete(spot_ref.collection("comments").document(comment_id))
    batch.update(spot_ref, {"commentCount": firestore.Increment(-1)})
    batch.commit()
