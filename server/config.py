"""Configuration lue dans le fichier .env (voir .env.example)."""
import os
from pathlib import Path

from dotenv import load_dotenv

load_dotenv()

PUBLIC_URL = os.environ["PUBLIC_URL"].rstrip("/")
GEOAPIFY_API_KEY = os.environ.get("GEOAPIFY_API_KEY", "")
UPLOAD_DIR = Path(os.environ.get("UPLOAD_DIR", "uploads"))
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
