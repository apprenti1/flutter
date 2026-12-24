"""Tests de l'API contre les émulateurs Firebase (tool/dev.sh test).

Les tests appellent l'API dans le même processus (TestClient), mais tout le reste
est réel : jetons de l'émulateur Auth, lectures et écritures dans l'émulateur
Firestore. Au début de la session, les émulateurs sont vidés puis remplis avec
les données de démo (mêmes ids que data.js) : chaque test travaille sur des
données différentes pour ne pas dépendre des autres.
"""
import os
import socket
import sys
import tempfile
import uuid
from pathlib import Path

import httpx
import pytest

# Variables posées AVANT d'importer l'API : jamais la vraie base, jamais le compte de service
os.environ["FIRESTORE_EMULATOR_HOST"] = os.environ.get("FIRESTORE_EMULATOR_HOST", "127.0.0.1:8080")
os.environ["FIREBASE_AUTH_EMULATOR_HOST"] = os.environ.get("FIREBASE_AUTH_EMULATOR_HOST", "127.0.0.1:9099")
os.environ["GCLOUD_PROJECT"] = "spotshare-dc95e"
os.environ["PUBLIC_URL"] = "http://testserver"
os.environ["UPLOAD_DIR"] = tempfile.mkdtemp(prefix="spotshare-tests-")

SERVER_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(SERVER_DIR))
sys.path.insert(0, str(SERVER_DIR / "scripts"))

AUTH_URL = f"http://{os.environ['FIREBASE_AUTH_EMULATOR_HOST']}/identitytoolkit.googleapis.com/v1"


def _emulators_running() -> bool:
    for host in (os.environ["FIRESTORE_EMULATOR_HOST"], os.environ["FIREBASE_AUTH_EMULATOR_HOST"]):
        name, port = host.split(":")
        try:
            socket.create_connection((name, int(port)), timeout=1).close()
        except OSError:
            return False
    return True


if not _emulators_running():
    pytest.exit("Émulateurs Firebase arrêtés : lancez d'abord tool/dev.sh (ou tool/dev.sh test).", returncode=2)

import seed  # noqa: E402
import seed_data  # noqa: E402
from fastapi.testclient import TestClient  # noqa: E402
from firebase import db as firestore_db  # noqa: E402
from main import app  # noqa: E402

_http = httpx.Client(trust_env=False, timeout=30)
_tokens: dict[str, str] = {}


@pytest.fixture(scope="session", autouse=True)
def seeded():
    seed.seed_emulators()


@pytest.fixture(scope="session")
def client() -> TestClient:
    return TestClient(app)


@pytest.fixture(scope="session")
def db():
    return firestore_db


def _sign_in(email: str, password: str) -> str:
    response = _http.post(f"{AUTH_URL}/accounts:signInWithPassword?key=any",
                          json={"email": email, "password": password, "returnSecureToken": True})
    response.raise_for_status()
    return response.json()["idToken"]


def headers(uid: str) -> dict:
    """En-tête Authorization d'un compte de démo (me, lea, yanis, sarah, tom, nina, spam)."""
    if uid not in _tokens:
        _tokens[uid] = _sign_in(f"{uid}@{seed_data.EMAIL_DOMAIN}", seed_data.TEST_PASSWORD)
    return {"Authorization": f"Bearer {_tokens[uid]}"}


def new_account(display_name: str = "Test") -> tuple[str, dict]:
    """Crée un compte neuf dans l'émulateur Auth. Retourne (uid, en-têtes)."""
    response = _http.post(f"{AUTH_URL}/accounts:signUp?key=any", json={
        "email": f"{uuid.uuid4().hex[:10]}@{seed_data.EMAIL_DOMAIN}", "password": "secret123",
        "displayName": display_name, "returnSecureToken": True,
    })
    response.raise_for_status()
    body = response.json()
    return body["localId"], {"Authorization": f"Bearer {body['idToken']}"}


def new_member(client: TestClient, display_name: str = "Test") -> tuple[str, dict]:
    """Compte neuf avec son profil créé par POST /me/profile."""
    uid, auth = new_account(display_name)
    assert client.post("/me/profile", json={"displayName": display_name}, headers=auth).status_code == 201
    return uid, auth


# Fichiers minimaux reconnus par leurs octets magiques
PNG = b"\x89PNG\r\n\x1a\n" + b"\x00" * 64
MP4 = b"\x00\x00\x00\x18ftypmp42" + b"\x00" * 64


def upload(client: TestClient, auth: dict, content: bytes = PNG, name: str = "x.png", **form) -> dict:
    response = client.post("/media", files={"file": (name, content)}, data=form, headers=auth)
    assert response.status_code == 201, response.text
    return response.json()
