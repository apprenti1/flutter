"""Accès Firestore pour les spots et leurs notes.

Collections : spots/{spotId} et spots/{spotId}/ratings/{uid}
"""
from firebase_admin import firestore
from google.api_core.exceptions import AlreadyExists

from entities.rating import RatingResult, average
from firebase import db
from repositories import post_repository

spots = db.collection("spots")
EMPTY_HISTOGRAM = {"1": 0, "2": 0, "3": 0, "4": 0, "5": 0}


def find_by_id(spot_id: str) -> dict | None:
    snapshot = spots.document(spot_id).get()
    return {**snapshot.to_dict(), "id": snapshot.id} if snapshot.exists else None


def create(spot_id: str, data: dict) -> bool:
    """Crée le spot. Retourne False s'il existait déjà (renvoi après une synchro hors-ligne)."""
    try:
        spots.document(spot_id).create({
            **data, "createdAt": firestore.SERVER_TIMESTAMP, "updatedAt": firestore.SERVER_TIMESTAMP,
        })
        return True
    except AlreadyExists:
        return False


def update(spot_id: str, changes: dict) -> None:
    spots.document(spot_id).update({**changes, "updatedAt": firestore.SERVER_TIMESTAMP})


def cover_of(post: dict) -> str | None:
    """Premier média du post, ou son poster si c'est une vidéo."""
    media = post["media"][0] if post.get("media") else None
    if media is None:
        return None
    return media.get("posterUrl") if media["type"] == "video" else media["url"]


def _timestamp(post: dict) -> float:
    created_at = post.get("createdAt")
    return created_at.timestamp() if created_at else 0


def refresh_posts(spot_id: str) -> None:
    """SPOT-25 et SPOT-26 : recalcule postCount (posts visibles) et la couverture
    (post visible le plus aimé, puis le plus récent) à partir des posts du spot.

    Appelée après chaque création, suppression, masquage, J'aime ou fusion. Le
    recalcul complet est simple et se corrige tout seul s'il a raté une fois.
    """
    visible = [post for post in post_repository.of_spot(spot_id) if not post.get("hidden")]
    visible.sort(key=lambda post: (post.get("likeCount", 0), _timestamp(post)), reverse=True)
    best = visible[0] if visible else None
    spots.document(spot_id).update({
        "postCount": len(visible),
        "coverUrl": cover_of(best) if best else None,
        "coverPostId": best["id"] if best else None,
    })


def rate(spot_id: str, uid: str, value: int) -> tuple[RatingResult, int | None] | None:
    """Enregistre la note et recalcule la moyenne et la répartition (NOTE-12)
    dans une transaction, pour que deux notes simultanées ne faussent pas le calcul.

    Retourne (résultat, ancienne note ou None), ou None si le spot n'existe pas.
    """
    spot_ref = spots.document(spot_id)
    rating_ref = spot_ref.collection("ratings").document(uid)

    @firestore.transactional
    def run(transaction):
        spot = spot_ref.get(transaction=transaction)
        if not spot.exists:
            return None
        previous = rating_ref.get(transaction=transaction)
        previous_value = previous.get("value") if previous.exists else None

        data = spot.to_dict()
        count = data["ratingCount"] + (1 if previous_value is None else 0)
        total = data["ratingSum"] - (previous_value or 0) + value
        histogram = {**EMPTY_HISTOGRAM, **data.get("ratingHistogram", {})}
        if previous_value is not None:
            histogram[str(previous_value)] -= 1
        histogram[str(value)] += 1

        transaction.set(rating_ref, {"value": value, "updatedAt": firestore.SERVER_TIMESTAMP})
        transaction.update(spot_ref, {
            "ratingCount": count, "ratingSum": total,
            "ratingAverage": average(total, count), "ratingHistogram": histogram,
        })
        return RatingResult(rating_count=count, rating_average=average(total, count)), previous_value

    return run(db.transaction())


def _favorites_of(spot_id: str):
    """Tous les favoris qui pointent vers ce spot, chez tous les utilisateurs (FAV-09)."""
    return db.collection_group("favorites").where("spotId", "==", spot_id).stream()


def delete(spot_id: str) -> list[str]:
    """SPOT-23 : supprime le spot, ses notes, tous ses posts (avec leurs fichiers)
    et les favoris qui pointent vers lui. Retourne les auteurs des posts supprimés."""
    authors = set()
    for post in post_repository.of_spot(spot_id):
        post_repository.delete(post)
        authors.add(post["authorId"])
    for favorite in _favorites_of(spot_id):
        favorite.reference.delete()
    db.recursive_delete(spots.document(spot_id))
    return list(authors)


def merge(source_id: str, target_id: str) -> int:
    """MOD-15 : fusionne le spot source dans le spot cible. Retourne le nombre de posts déplacés.

    1. les posts de la source passent sur la cible (champ spotId) ;
    2. les notes sont réunies : si quelqu'un a noté les deux, la note de la cible est gardée ;
    3. les favoris de la source deviennent des favoris de la cible, sans doublon ;
    4. la source devient status = merged, mergedInto = cible.
    Les écritures sont faites par lots de 500 au plus (limite de Firestore).
    """
    source_ref, target_ref = spots.document(source_id), spots.document(target_id)

    # 1. Posts
    moved = post_repository.of_spot(source_id)
    for start in range(0, len(moved), 500):
        batch = db.batch()
        for post in moved[start:start + 500]:
            batch.update(post_repository.posts.document(post["id"]), {"spotId": target_id})
        batch.commit()

    # 2. Notes : on ajoute les compteurs de la source à ceux de la cible, moins les doublons
    source, target = source_ref.get().to_dict(), target_ref.get().to_dict()
    count, total = source["ratingCount"], source["ratingSum"]
    histogram = {**EMPTY_HISTOGRAM, **target.get("ratingHistogram", {})}
    for key, n in source.get("ratingHistogram", {}).items():
        histogram[key] = histogram.get(key, 0) + n
    batch = db.batch()
    for rating in source_ref.collection("ratings").stream():
        value = rating.get("value")
        if target_ref.collection("ratings").document(rating.id).get().exists:
            count, total = count - 1, total - value  # la note de la cible est gardée
            histogram[str(value)] -= 1
        else:
            batch.set(target_ref.collection("ratings").document(rating.id), rating.to_dict())
        batch.delete(rating.reference)
    new_count, new_total = target["ratingCount"] + count, target["ratingSum"] + total
    batch.update(target_ref, {
        "ratingCount": new_count, "ratingSum": new_total,
        "ratingAverage": average(new_total, new_count), "ratingHistogram": histogram,
        "updatedAt": firestore.SERVER_TIMESTAMP,
    })
    # La source est vidée dans le même lot : une relance ne compte pas deux fois ses notes
    batch.update(source_ref, {
        "ratingCount": 0, "ratingSum": 0, "ratingAverage": 0, "ratingHistogram": EMPTY_HISTOGRAM,
    })
    batch.commit()

    # 3. Favoris
    for favorite in _favorites_of(source_id):
        user_favorites = favorite.reference.parent
        target_favorite = user_favorites.document(target_id)
        if not target_favorite.get().exists:
            target_favorite.set({"spotId": target_id, "createdAt": favorite.get("createdAt")})
        favorite.reference.delete()

    # 4. Source fusionnée, puis couverture et compteur de la cible
    source_ref.update({
        "status": "merged", "mergedInto": target_id, "postCount": 0,
        "coverUrl": None, "coverPostId": None, "updatedAt": firestore.SERVER_TIMESTAMP,
    })
    refresh_posts(target_id)
    return len(moved)
