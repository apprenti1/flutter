"""Entité Comment : un commentaire sur un post (sur un spot en v1)."""
from pydantic import BaseModel, ConfigDict, Field


class CommentCreate(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)

    text: str = Field(min_length=1, max_length=500)

    def to_firestore(self, author_id: str, author_name: str, author_avatar_url: str | None) -> dict:
        return {
            "text": self.text,
            "authorId": author_id,
            "authorName": author_name,
            "authorAvatarUrl": author_avatar_url,
        }
