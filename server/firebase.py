"""Connexion à Firebase avec le compte de service (Admin SDK).

L'Admin SDK fonctionne sur le forfait gratuit Spark et n'est pas soumis aux
règles Firestore : c'est pour ça que les écritures sensibles passent par l'API.
"""
import firebase_admin
from firebase_admin import firestore

import config  # noqa: F401  (charge GOOGLE_APPLICATION_CREDENTIALS depuis .env)

firebase_admin.initialize_app()
db = firestore.client()
