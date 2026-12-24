"""Entité Report : signalement d'un post, d'un commentaire, d'un spot ou d'un utilisateur."""
from enum import Enum

from pydantic import BaseModel, ConfigDict, Field, model_validator
from pydantic.alias_generators import to_camel


class TargetType(str, Enum):
    post = "post"
    comment = "comment"
    spot = "spot"
    user = "user"


class Reason(str, Enum):
    spam = "spam"
    inappropriate = "inappropriate"
    wrong_info = "wrong_info"
    duplicate = "duplicate"
    other = "other"


class ReportCreate(BaseModel):
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True, str_strip_whitespace=True)

    target_type: TargetType
    target_id: str = Field(min_length=1)
    post_id: str | None = None  # obligatoire pour un commentaire (chemin posts/{postId}/comments)
    reason: Reason
    details: str = Field(default="", max_length=500)

    @model_validator(mode="after")
    def comment_needs_post(self):
        if self.target_type == TargetType.comment and not self.post_id:
            raise ValueError("postId est obligatoire pour signaler un commentaire")
        return self


class ReportTarget(BaseModel):
    """Cible d'une action groupée sur les signalements (classer sans suite, résoudre)."""
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)

    target_type: TargetType
    target_id: str = Field(min_length=1)
