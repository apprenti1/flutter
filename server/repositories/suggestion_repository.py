"""Accès Firestore pour les propositions de modification : editSuggestions/{id}."""
from firebase_admin import firestore

from firebase import db

suggestions = db.collection("editSuggestions")
spots = db.collection("spots")


def find_by_id(suggestion_id: str) -> dict | None:
    snapshot = suggestions.document(suggestion_id).get()
    return {**snapshot.to_dict(), "id": snapshot.id} if snapshot.exists else None


def has_pending(spot_id: str, author_id: str) -> bool:
    query = suggestions.where("spotId", "==", spot_id).where("authorId", "==", author_id) \
        .where("status", "==", "pending").limit(1)
    return any(True for _ in query.stream())


def create(data: dict) -> str:
    ref = suggestions.document()
    ref.set({**data, "status": "pending", "reviewedBy": None, "reviewedAt": None, "rejectReason": None,
             "createdAt": firestore.SERVER_TIMESTAMP})
    return ref.id


def approve(suggestion_id: str, reviewer: str) -> str:
    """MOD-04 : applique les valeurs `to` au spot dans une transaction.

    Retourne "ok", "not_pending" (déjà traitée), "conflict" (la fiche a changé
    depuis la proposition) ou "spot_missing".
    """
    suggestion_ref = suggestions.document(suggestion_id)

    @firestore.transactional
    def run(transaction):
        suggestion = suggestion_ref.get(transaction=transaction).to_dict()
        if suggestion["status"] != "pending":
            return "not_pending"
        spot_ref = spots.document(suggestion["spotId"])
        spot = spot_ref.get(transaction=transaction)
        if not spot.exists or spot.get("status") != "active":
            return "spot_missing"
        current = spot.to_dict()
        changes = suggestion["changes"]
        if any(current.get(field) != change["from"] for field, change in changes.items()):
            return "conflict"
        transaction.update(spot_ref, {
            **{field: change["to"] for field, change in changes.items()},
            "updatedAt": firestore.SERVER_TIMESTAMP,
        })
        transaction.update(suggestion_ref, {
            "status": "approved", "reviewedBy": reviewer, "reviewedAt": firestore.SERVER_TIMESTAMP,
        })
        return "ok"

    return run(db.transaction())


def reject(suggestion_id: str, reviewer: str, reason: str) -> None:
    suggestions.document(suggestion_id).update({
        "status": "rejected", "reviewedBy": reviewer, "reviewedAt": firestore.SERVER_TIMESTAMP,
        "rejectReason": reason,
    })


def close_pending_for_spot(spot_id: str, reason: str) -> int:
    """MOD-07 : spot fusionné ou supprimé -> ses propositions en attente sont refusées."""
    query = suggestions.where("spotId", "==", spot_id).where("status", "==", "pending")
    closed = 0
    for doc in query.stream():
        doc.reference.update({"status": "rejected", "rejectReason": reason,
                              "reviewedBy": "system", "reviewedAt": firestore.SERVER_TIMESTAMP})
        closed += 1
    return closed
