"""Entité Spot (v2) : un LIEU. Il ne porte plus de média, il regroupe des posts."""
from enum import Enum
from typing import Annotated
from uuid import UUID, uuid4

from pydantic import BaseModel, ConfigDict, Field, field_validator
from pydantic.alias_generators import to_camel

# Champs qu'on peut modifier (PATCH) ou proposer de modifier (suggestion)
EDITABLE_FIELDS = ("title", "description", "category", "address", "location", "tags")

Tag = Annotated[str, Field(max_length=30)]  # décision 7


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


def normalize_tags(tags):
    """Minuscules, sans espaces, sans vides ni doublons (SPOT-08)."""
    if not isinstance(tags, list):
        return tags
    cleaned = [str(tag).strip().lower() for tag in tags if str(tag).strip()]
    return list(dict.fromkeys(cleaned))


class SpotCreate(BaseModel):
    # Le JSON utilise le camelCase comme Dart ; un champ inconnu (ex. photoUrls) -> 422
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True,
                              str_strip_whitespace=True, extra="forbid")

    # Généré par l'app : un spot créé hors-ligne puis renvoyé deux fois n'est pas dupliqué
    id: UUID = Field(default_factory=uuid4)
    title: str = Field(min_length=3, max_length=80)
    description: str = Field(default="", max_length=2000)
    category: Category
    address: str = Field(default="", max_length=200)
    location: Location
    tags: list[Tag] = Field(default=[], max_length=10)

    # mode="before" : on nettoie AVANT de vérifier la limite de 10 tags
    _normalize_tags = field_validator("tags", mode="before")(normalize_tags)

    def to_firestore(self, author_id: str, author_name: str) -> dict:
        """Document Firestore d'un nouveau spot (SPOT-20). createdAt est ajouté par le repository."""
        return {
            **self.model_dump(mode="json", by_alias=True, exclude={"id"}),
            "authorId": author_id,
            "authorName": author_name,
            "ratingCount": 0,
            "ratingSum": 0,
            "ratingAverage": 0,
            "ratingHistogram": {"1": 0, "2": 0, "3": 0, "4": 0, "5": 0},
            "postCount": 0,
            "coverUrl": None,
            "coverPostId": None,
            "status": "active",
            "mergedInto": None,
        }


class SpotUpdate(BaseModel):
    """Modification d'un spot : seulement les champs envoyés (SPOT-21)."""
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True,
                              str_strip_whitespace=True, extra="forbid")

    title: str | None = Field(default=None, min_length=3, max_length=80)
    description: str | None = Field(default=None, max_length=2000)
    category: Category | None = None
    address: str | None = Field(default=None, max_length=200)
    location: Location | None = None
    tags: list[Tag] | None = Field(default=None, max_length=10)

    _normalize_tags = field_validator("tags", mode="before")(normalize_tags)

    def changes(self) -> dict:
        """Les champs réellement envoyés, au format Firestore."""
        return self.model_dump(mode="json", by_alias=True, exclude_unset=True, exclude_none=True)
