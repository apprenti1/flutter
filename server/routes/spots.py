"""Création, modification, suppression, notation des spots et propositions de modification.

La lecture des spots ne passe pas par l'API : l'app lit Firestore directement
(temps réel + cache hors-ligne intégré au SDK).
"""
from fastapi import APIRouter, HTTPException, Response

from auth import ActiveUser, CurrentUser
from entities.rating import RatingCreate, RatingResult
from entities.spot import SpotCreate, SpotUpdate
from entities.suggestion import SuggestionCreate
from errors import forbidden, not_found
from repositories import (audit_repository, notification_repository, post_repository, report_repository,
                          spot_repository, suggestion_repository, user_repository)

router = APIRouter(prefix="/spots", tags=["Spots"])


def find_active_spot(spot_id: str) -> dict:
    """Le spot, ou 404 s'il n'existe pas et 409 s'il a été fusionné."""
    spot = spot_repository.find_by_id(spot_id)
    if spot is None:
        raise not_found("Spot")
    if spot.get("status") == "merged":
        raise HTTPException(status_code=409, detail="Ce spot a été fusionné dans un autre")
    return spot


def can_edit(user: CurrentUser, spot: dict) -> bool:
    """ROLE-03 : le créateur du spot ou un modérateur."""
    return spot["authorId"] == user.uid or user.is_moderator


@router.post("", status_code=201)
def create_spot(user: ActiveUser, spot: SpotCreate, response: Response) -> dict:
    created = spot_repository.create(str(spot.id), spot.to_firestore(user.uid, user.name))
    if not created:
        response.status_code = 200  # déjà synchronisé : on ne recrée pas
    else:
        user_repository.refresh_counters(user.uid)
    return {"id": str(spot.id)}


@router.patch("/{spot_id}")
def update_spot(user: ActiveUser, spot_id: str, body: SpotUpdate) -> dict:
    """SPOT-21 : modification directe par le créateur ou un modérateur."""
    spot = find_active_spot(spot_id)
    if not can_edit(user, spot):
        raise forbidden("Seul le créateur ou un modérateur peut modifier ce spot", "not_owner")
    changes = body.changes()
    if not changes:
        raise HTTPException(status_code=422, detail="Aucun champ à modifier")
    spot_repository.update(spot_id, changes)
    if spot["authorId"] != user.uid:
        audit_repository.log(user.uid, "edit_spot", "spot", spot_id, {"fields": sorted(changes)})
    return {"id": spot_id}


@router.delete("/{spot_id}", status_code=204)
def delete_spot(user: ActiveUser, spot_id: str) -> None:
    """SPOT-22 : un modérateur peut toujours supprimer ; le créateur seulement si
    aucun post d'un autre utilisateur n'est rattaché au spot (décision 16)."""
    spot = spot_repository.find_by_id(spot_id)
    if spot is None:
        raise not_found("Spot")
    is_author = spot["authorId"] == user.uid
    if not is_author and not user.is_moderator:
        raise forbidden("Seul le créateur ou un modérateur peut supprimer ce spot", "not_owner")
    if not user.is_moderator:
        others = [p for p in post_repository.of_spot(spot_id) if p["authorId"] != user.uid]
        if others:
            raise HTTPException(status_code=409, detail="Ce spot contient des posts d'autres utilisateurs")

    authors = spot_repository.delete(spot_id)
    suggestion_repository.close_pending_for_spot(spot_id, "spot_deleted")
    report_repository.close_and_notify("spot", spot_id, "resolved", user.uid, "delete_spot")
    if not is_author:
        audit_repository.log(user.uid, "delete_spot", "spot", spot_id, {"title": spot.get("title")})
    for uid in {spot["authorId"], *authors}:
        user_repository.refresh_counters(uid)


@router.put("/{spot_id}/rating")
def rate_spot(user: ActiveUser, spot_id: str, rating: RatingCreate) -> RatingResult:
    spot = find_active_spot(spot_id)
    result, previous = spot_repository.rate(spot_id, user.uid, rating.value)
    if previous != rating.value:  # NOTE-13 : à la première note et à chaque changement
        notification_repository.notify(spot["authorId"], "rating", user.uid, spot_id=spot_id, value=rating.value)
    return result


@router.post("/{spot_id}/suggestions", status_code=201)
def suggest_edit(user: ActiveUser, spot_id: str, body: SuggestionCreate) -> dict:
    """MOD-01 à MOD-03 : proposition de modification par quelqu'un qui ne peut pas modifier."""
    spot = find_active_spot(spot_id)
    if can_edit(user, spot):
        raise HTTPException(status_code=400, detail="Modifiez le spot directement")
    wanted = body.changes.changes()
    changes = {field: {"from": spot.get(field), "to": value}
               for field, value in wanted.items() if spot.get(field) != value}
    if not changes:
        raise HTTPException(status_code=422, detail="La proposition ne change rien")
    if suggestion_repository.has_pending(spot_id, user.uid):
        raise HTTPException(status_code=409, detail="Vous avez déjà une proposition en attente pour ce spot")
    suggestion_id = suggestion_repository.create({
        "spotId": spot_id, "authorId": user.uid, "changes": changes, "reason": body.reason,
    })
    return {"id": suggestion_id}
