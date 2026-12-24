"""API SpotShare : remplace Cloud Functions et Cloud Storage.

- Lectures : l'app lit Firestore directement (temps réel + hors-ligne).
- Écritures (spots, posts, J'aime, commentaires, notes, messages, modération) :
  via cette API, qui vérifie l'utilisateur, son rôle et son statut, valide les
  données puis écrit dans Firestore.
- Photos et vidéos : stockées sur ce serveur et servies sous /uploads.
- Géocodage : relayé vers Geoapify pour cacher la clé API.

Lancer en local : uvicorn main:app --reload    Documentation : /docs
"""
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from config import UPLOAD_DIR
from errors import http_error_handler
from routes import (admin_moderation, admin_users, comments, conversations, geocode, me, media, photos,
                    post_comments, posts, reports, spots, users)

app = FastAPI(title="SpotShare API", version="2.0")

# Erreurs : {"detail"} et, pour un 403, {"code"} (suspended, forbidden_role, not_owner…)
app.add_exception_handler(HTTPException, http_error_handler)

# L'app web Flutter lancée en local (http://localhost:<port>) peut appeler l'API.
# Sans effet en production : l'app mobile n'est pas soumise au CORS.
app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_methods=["*"],
    allow_headers=["*"],
)

for module in (me, spots, posts, post_comments, comments, media, photos, reports, users, conversations,
               admin_moderation, admin_users, geocode):
    app.include_router(module.router)
app.mount("/uploads", StaticFiles(directory=UPLOAD_DIR), name="uploads")


@app.get("/health", tags=["Santé"])
def health() -> dict:
    return {"status": "ok"}
