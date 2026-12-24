"""Entité EditSuggestion : proposition de modification d'un spot (MOD-01 à MOD-05)."""
from pydantic import BaseModel, ConfigDict, Field

from entities.spot import SpotUpdate


class SuggestionCreate(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)

    # Mêmes champs et mêmes contraintes qu'une modification directe
    changes: SpotUpdate
    reason: str = Field(min_length=1, max_length=500)  # décision 18 : raison obligatoire


class RejectRequest(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)

    reason: str = Field(min_length=1, max_length=500)
