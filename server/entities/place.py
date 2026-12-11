"""Entité Place : un résultat de recherche d'adresse."""
from pydantic import BaseModel


class Place(BaseModel):
    label: str
    lat: float
    lng: float
