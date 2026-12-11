"""Recherche d'adresse et géocodage inverse.

L'API relaie les requêtes vers Geoapify en ajoutant la clé : l'app Flutter ne
connaît jamais la clé (exigence « masquage des clés d'API » du sujet).
"""
from typing import Literal

import httpx
from fastapi import APIRouter, HTTPException, Query

from auth import User
from config import GEOAPIFY_API_KEY
from entities.place import Place

router = APIRouter(prefix="/geocode", tags=["Géocodage"])

GEOAPIFY_URL = "https://api.geoapify.com/v1/geocode"


def _call_geoapify(endpoint: str, params: dict) -> list[Place]:
    try:
        response = httpx.get(
            f"{GEOAPIFY_URL}/{endpoint}",
            params={**params, "format": "json", "apiKey": GEOAPIFY_API_KEY},
            timeout=10,
        )
        response.raise_for_status()
    except httpx.HTTPError:
        raise HTTPException(status_code=502, detail="Service de géocodage indisponible")
    return [Place(label=r["formatted"], lat=r["lat"], lng=r["lon"]) for r in response.json().get("results", [])]


@router.get("/search")
def search_address(
    user: User,
    q: str = Query(min_length=3, max_length=200),
    lang: Literal["fr", "en"] = "fr",
) -> list[Place]:
    """Suggestions d'adresses pendant la saisie."""
    return _call_geoapify("autocomplete", {"text": q, "limit": 5, "lang": lang})


@router.get("/reverse")
def reverse_geocode(
    user: User,
    lat: float = Query(ge=-90, le=90),
    lng: float = Query(ge=-180, le=180),
    lang: Literal["fr", "en"] = "fr",
) -> Place | None:
    """Adresse correspondant à une position GPS."""
    places = _call_geoapify("reverse", {"lat": lat, "lon": lng, "lang": lang})
    return places[0] if places else None
