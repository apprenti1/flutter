"""Entités de la messagerie : conversation (1-à-1 ou groupe) et message."""
from pydantic import BaseModel, ConfigDict, Field, model_validator
from pydantic.alias_generators import to_camel

MAX_GROUP_SIZE = 20  # décision 25


class ConversationCreate(BaseModel):
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True, str_strip_whitespace=True)

    participant_ids: list[str] = Field(min_length=1, max_length=MAX_GROUP_SIZE)
    name: str | None = Field(default=None, max_length=50)


class MessageCreate(BaseModel):
    """Exactement un contenu : un texte, un spot partagé ou un post partagé (MSG-03)."""
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True, str_strip_whitespace=True)

    text: str | None = Field(default=None, min_length=1, max_length=1000)
    spot_id: str | None = Field(default=None, min_length=1)
    post_id: str | None = Field(default=None, min_length=1)

    @model_validator(mode="after")
    def exactly_one_content(self):
        if sum(value is not None for value in (self.text, self.spot_id, self.post_id)) != 1:
            raise ValueError("un message contient exactement un texte, un spotId ou un postId")
        return self
