"""MEDIA-01 à MEDIA-03 : envoi de photos et de vidéos."""
import shutil

import pytest

from tests.conftest import MP4, PNG, headers, upload


def test_media_01_image(client):
    body = upload(client, headers("tom"))
    assert body["type"] == "image" and body["url"].startswith("http://testserver/uploads/tom_")
    assert body["url"].endswith(".png")


def test_media_01_format_refuse(client):
    gif = b"GIF89a" + b"\x00" * 32
    assert client.post("/media", files={"file": ("x.gif", gif)}, headers=headers("tom")).status_code == 415
    mov = b"\x00\x00\x00\x14ftypqt  " + b"\x00" * 32  # QuickTime (décision 11 : MP4 seulement)
    assert client.post("/media", files={"file": ("x.mov", mov)}, headers=headers("tom")).status_code == 415


def test_media_02_tailles(client):
    big_image = PNG + b"\x00" * (5 * 1024 * 1024)
    assert client.post("/media", files={"file": ("x.png", big_image)}, headers=headers("tom")).status_code == 413


@pytest.mark.skipif(shutil.which("ffprobe") is not None, reason="avec ffprobe, la durée vient du fichier")
def test_media_03_duree_video_envoyee_par_l_app(client):
    body = upload(client, headers("tom"), MP4, "v.mp4", durationSec="60")
    assert body["type"] == "video" and body["durationSec"] == 60 and body["url"].endswith(".mp4")
    too_long = client.post("/media", files={"file": ("v.mp4", MP4)}, data={"durationSec": "60.04"}, headers=headers("tom"))
    assert too_long.status_code == 422 and "60 s" in too_long.json()["detail"]
    unknown = client.post("/media", files={"file": ("v.mp4", MP4)}, headers=headers("tom"))
    assert unknown.status_code == 422


def test_role_05_suspendu_ne_peut_pas_envoyer(client):
    response = client.post("/media", files={"file": ("x.png", PNG)}, headers=headers("spam"))
    assert response.status_code == 403 and response.json()["code"] == "suspended"
