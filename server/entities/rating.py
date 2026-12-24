"""Entité Rating : une note de 1 à 5, une seule par utilisateur et par spot."""
from decimal import ROUND_HALF_UP, Decimal

from pydantic import BaseModel, Field


class RatingCreate(BaseModel):
    value: int = Field(ge=1, le=5, strict=True)


class RatingResult(BaseModel):
    """Réponse renvoyée après une note : la nouvelle moyenne du spot."""
    rating_count: int = Field(serialization_alias="ratingCount")
    rating_average: float = Field(serialization_alias="ratingAverage")


def average(total: int, count: int) -> float:
    """Moyenne au dixième, arrondie au demi-supérieur comme data.js (décision 3) : 17/4 = 4.25 -> 4.3."""
    if count == 0:
        return 0
    return float((Decimal(total) / Decimal(count)).quantize(Decimal("0.1"), rounding=ROUND_HALF_UP))
