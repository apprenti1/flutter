"""Configuration lue dans le fichier .env (voir .env.example).

En développement local (tool/dev.sh), les variables FIRESTORE_EMULATOR_HOST et
FIREBASE_AUTH_EMULATOR_HOST pointent vers les émulateurs Firebase : l'API ne
touche alors jamais la vraie base.
"""
import os
from pathlib import Path

from dotenv import load_dotenv

load_dotenv()

PUBLIC_URL = os.environ["PUBLIC_URL"].rstrip("/")
GEOAPIFY_API_KEY = os.environ.get("GEOAPIFY_API_KEY", "")
UPLOAD_DIR = Path(os.environ.get("UPLOAD_DIR", "uploads"))
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

# Mode émulateur : les deux émulateurs doivent être configurés
USE_EMULATORS = bool(os.environ.get("FIRESTORE_EMULATOR_HOST") and os.environ.get("FIREBASE_AUTH_EMULATOR_HOST"))
PROJECT_ID = os.environ.get("GCLOUD_PROJECT", "spotshare-dc95e")
