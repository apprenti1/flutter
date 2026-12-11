"""API SpotShare : remplace Cloud Functions et Cloud Storage.

- Lectures : l'app lit Firestore directement (temps réel + hors-ligne).
- Écritures sensibles (spots, notes, commentaires) : via cette API, qui vérifie
  l'utilisateur, valide les données puis écrit dans Firestore.
- Photos : stockées sur ce serveur et servies sous /uploads.
- Géocodage : relayé vers Geoapify pour cacher la clé API.

Lancer en local : uvicorn main:app --reload    Documentation : /docs
"""
from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles

from config import UPLOAD_DIR
from routes import comments, geocode, photos, spots

app = FastAPI(title="SpotShare API")

app.include_router(spots.router)
app.include_router(comments.router)
app.include_router(photos.router)
app.include_router(geocode.router)
app.mount("/uploads", StaticFiles(directory=UPLOAD_DIR), name="uploads")


@app.get("/health", tags=["Santé"])
def health() -> dict:
    return {"status": "ok"}
