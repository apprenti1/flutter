"""Entité Spot : données acceptées à la création, avec leurs contraintes."""
from enum import Enum
from uuid import UUID, uuid4

from pydantic import BaseModel, ConfigDict, Field, field_validator
from pydantic.alias_generators import to_camel

import storage


class Category(str, Enum):
    cafe = "cafe"
    viewpoint = "viewpoint"
    street_art = "street_art"
    restaurant = "restaurant"
    park = "park"
    other = "other"


class Location(BaseModel):
    lat: float = Field(ge=-90, le=90)
    lng: float = Field(ge=-180, le=180)


class SpotCreate(BaseModel):
    # Le JSON utilise le camelCase (photoUrls) comme Dart, le Python le snake_case (photo_urls)
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True, str_strip_whitespace=True)

    # Généré par l'app : un spot créé hors-ligne puis renvoyé deux fois n'est pas dupliqué
    id: UUID = Field(default_factory=uuid4)
    title: str = Field(min_length=3, max_length=80)
    description: str = Field(default="", max_length=2000)
    category: Category
    address: str = Field(default="", max_length=200)
    location: Location
    tags: list[str] = Field(default=[], max_length=10)
    photo_urls: list[str] = Field(min_length=1, max_length=6)

    # mode="before" : on nettoie AVANT de vérifier la limite de 10 tags
    # (minuscules, sans espaces, sans vides ni doublons)
    @field_validator("tags", mode="before")
    @classmethod
    def normalize_tags(cls, tags: list) -> list:
        if not isinstance(tags, list):
            return tags
        cleaned = [str(tag).strip().lower() for tag in tags if str(tag).strip()]
        return list(dict.fromkeys(cleaned))

    @field_validator("photo_urls")
    @classmethod
    def photos_uploaded_on_our_server(cls, urls: list[str]) -> list[str]:
        if not all(storage.is_our_photo(url) for url in urls):
            raise ValueError("les photos doivent d'abord être envoyées via POST /photos")
        return urls

    def to_firestore(self, author_id: str, author_name: str) -> dict:
        """Document Firestore d'un nouveau spot (createdAt est ajouté par le repository)."""
        return {
            **self.model_dump(mode="json", by_alias=True, exclude={"id"}),
            "authorId": author_id,
            "authorName": author_name,
            "ratingCount": 0,
            "ratingSum": 0,
            "ratingAverage": 0,
            "commentCount": 0,
        }
