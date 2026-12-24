"""Connexion à Firebase avec le compte de service (Admin SDK).

L'Admin SDK fonctionne sur le forfait gratuit Spark et n'est pas soumis aux
règles Firestore : c'est pour ça que les écritures sensibles passent par l'API.

En mode émulateur (développement local et tests), on n'utilise PAS le compte de
service : des identifiants anonymes suffisent et la vraie base n'est jamais touchée.
"""
import os
import warnings

import firebase_admin
from firebase_admin import credentials, firestore
from google.auth.credentials import AnonymousCredentials

import config


class _EmulatorCredential(credentials.Base):
    """Identifiants vides, acceptés par les émulateurs Firebase."""

    def get_credential(self):
        return AnonymousCredentials()


if config.USE_EMULATORS:
    # Par sécurité : on oublie le compte de service éventuellement lu dans .env
    os.environ.pop("GOOGLE_APPLICATION_CREDENTIALS", None)
    firebase_admin.initialize_app(_EmulatorCredential(), options={"projectId": config.PROJECT_ID})
else:
    firebase_admin.initialize_app()

db = firestore.client()

# On garde la forme courte .where("champ", "==", valeur), plus lisible que filter=FieldFilter(...)
warnings.filterwarnings("ignore", message="Detected filter using positional arguments")
