"""Entités des actions de modération : fusion de spots et réglages."""
from pydantic import BaseModel, ConfigDict, Field
from pydantic.alias_generators import to_camel


class MergeRequest(BaseModel):
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)

    target_id: str = Field(min_length=1)


class ModerationSettings(BaseModel):
    """settings/moderation : 0 désactive le masquage automatique (MOD-18)."""
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True)

    auto_hide_threshold: int = Field(ge=0, le=20, strict=True)
