"""Accès Firestore pour les spots et leurs notes.

Collections : spots/{spotId} et spots/{spotId}/ratings/{uid}
"""
from firebase_admin import firestore
from google.api_core.exceptions import AlreadyExists

from entities.rating import RatingResult
from firebase import db

spots = db.collection("spots")


def find_by_id(spot_id: str) -> dict | None:
    snapshot = spots.document(spot_id).get()
    return snapshot.to_dict() if snapshot.exists else None


def create(spot_id: str, data: dict) -> bool:
    """Crée le spot. Retourne False s'il existait déjà (renvoi après une synchro hors-ligne)."""
    try:
        spots.document(spot_id).create({**data, "createdAt": firestore.SERVER_TIMESTAMP})
        return True
    except AlreadyExists:
        return False


def delete(spot_id: str) -> None:
    """Supprime le spot avec ses commentaires et ses notes."""
    db.recursive_delete(spots.document(spot_id))


def rate(spot_id: str, uid: str, value: int) -> RatingResult | None:
    """Enregistre la note et recalcule la moyenne dans une transaction,
    pour que deux notes envoyées en même temps ne faussent pas le calcul."""
    spot_ref = spots.document(spot_id)
    rating_ref = spot_ref.collection("ratings").document(uid)

    @firestore.transactional
    def run(transaction):
        spot = spot_ref.get(transaction=transaction)
        if not spot.exists:
            return None
        previous = rating_ref.get(transaction=transaction)
        previous_value = previous.get("value") if previous.exists else None

        count = spot.get("ratingCount") + (1 if previous_value is None else 0)
        total = spot.get("ratingSum") - (previous_value or 0) + value
        average = round(total / count, 1)

        transaction.set(rating_ref, {"value": value, "updatedAt": firestore.SERVER_TIMESTAMP})
        transaction.update(spot_ref, {"ratingCount": count, "ratingSum": total, "ratingAverage": average})
        return RatingResult(rating_count=count, rating_average=average)

    return run(db.transaction())
