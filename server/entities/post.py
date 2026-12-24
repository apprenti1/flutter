"""Entité Post (v2) : une publication de 1 à 10 médias rattachée à un spot."""
import re
from typing import Literal
from uuid import UUID, uuid4

from pydantic import BaseModel, ConfigDict, Field, model_validator
from pydantic.alias_generators import to_camel

import storage

HASHTAG = re.compile(r"#([\w-]+)")
MENTION = re.compile(r"@([A-Za-z0-9._]{3,30})")


class Media(BaseModel):
    """Un élément de posts/{id}.media, tel que renvoyé par POST /media."""
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True, extra="forbid")

    type: Literal["image", "video"]
    url: str
    poster_url: str | None = None
    duration_sec: float | None = Field(default=None, gt=0, le=storage.MAX_VIDEO_SECONDS)
    width: int | None = Field(default=None, gt=0)
    height: int | None = Field(default=None, gt=0)

    @model_validator(mode="after")
    def check_consistency(self):
        """POST-03 : type cohérent avec l'extension, et une vidéo a toujours un poster et une durée."""
        if not storage.is_our_photo(self.url):
            raise ValueError("les médias doivent d'abord être envoyés via POST /media")
        if storage.media_type(self.url) != self.type:
            raise ValueError("le type du média ne correspond pas à son fichier")
        if self.type == "video":
            if not self.poster_url or storage.media_type(self.poster_url) != "image":
                raise ValueError("une vidéo doit avoir une image posterUrl")
            if not storage.is_our_photo(self.poster_url):
                raise ValueError("le poster doit d'abord être envoyé via POST /media")
            if self.duration_sec is None:
                raise ValueError("une vidéo doit avoir une durée durationSec")
        return self

    def urls(self) -> list[str]:
        return [url for url in (self.url, self.poster_url) if url]


class PostCreate(BaseModel):
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True,
                              str_strip_whitespace=True, extra="forbid")

    # Généré par l'app : un post créé hors-ligne puis renvoyé deux fois n'est pas dupliqué
    id: UUID = Field(default_factory=uuid4)
    spot_id: str = Field(min_length=1)
    media: list[Media] = Field(min_length=1, max_length=10)
    caption: str = Field(default="", max_length=2200)


class PostUpdate(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid")

    caption: str = Field(max_length=2200)


def extract_hashtags(caption: str) -> list[str]:
    """POST-14 : "Golden #Hour à #paris #hour" -> ["hour", "paris"]."""
    tags = [tag.lower() for tag in HASHTAG.findall(caption)]
    return list(dict.fromkeys(tags))[:30]


def extract_handles(text: str) -> list[str]:
    """Pseudos cités avec @ (sans doublon). Le point final d'une phrase est retiré."""
    handles = [handle.lower().rstrip(".") for handle in MENTION.findall(text)]
    return list(dict.fromkeys(handle for handle in handles if len(handle) >= 3))
