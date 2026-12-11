"""Entité Rating : une note de 1 à 5, une seule par utilisateur et par spot."""
from pydantic import BaseModel, Field


class RatingCreate(BaseModel):
    value: int = Field(ge=1, le=5)


class RatingResult(BaseModel):
    """Réponse renvoyée après une note : la nouvelle moyenne du spot."""
    rating_count: int = Field(serialization_alias="ratingCount")
    rating_average: float = Field(serialization_alias="ratingAverage")
