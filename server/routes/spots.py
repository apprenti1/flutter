"""Création, suppression et notation des spots.

La lecture des spots ne passe pas par l'API : l'app lit Firestore directement
(temps réel + cache hors-ligne intégré au SDK).
"""
from fastapi import APIRouter, HTTPException, Response

import storage
from auth import User
from entities.rating import RatingCreate, RatingResult
from entities.spot import SpotCreate
from repositories import spot_repository

router = APIRouter(prefix="/spots", tags=["Spots"])


@router.post("", status_code=201)
def create_spot(user: User, spot: SpotCreate, response: Response) -> dict:
    if not all(storage.is_owned_by(url, user.uid) for url in spot.photo_urls):
        raise HTTPException(status_code=403, detail="Vous ne pouvez utiliser que vos propres photos")
    created = spot_repository.create(str(spot.id), spot.to_firestore(user.uid, user.name))
    if not created:
        response.status_code = 200  # déjà synchronisé : on ne recrée pas
    return {"id": str(spot.id)}


@router.delete("/{spot_id}", status_code=204)
def delete_spot(user: User, spot_id: str) -> None:
    spot = spot_repository.find_by_id(spot_id)
    if spot is None:
        raise HTTPException(status_code=404, detail="Spot introuvable")
    if spot["authorId"] != user.uid:
        raise HTTPException(status_code=403, detail="Seul l'auteur peut supprimer ce spot")
    spot_repository.delete(spot_id)
    storage.delete_photos(spot["photoUrls"])


@router.put("/{spot_id}/rating")
def rate_spot(user: User, spot_id: str, rating: RatingCreate) -> RatingResult:
    result = spot_repository.rate(spot_id, user.uid, rating.value)
    if result is None:
        raise HTTPException(status_code=404, detail="Spot introuvable")
    return result
