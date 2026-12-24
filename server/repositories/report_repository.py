"""Accès Firestore pour les signalements : reports/{targetType}_{targetId}_{reporterId}.

L'id est déterministe : une personne n'a qu'un signalement par cible (MOD-09).
"""
from firebase_admin import firestore

from firebase import db
from repositories import notification_repository

reports = db.collection("reports")


def report_id(target_type: str, target_id: str, reporter_id: str) -> str:
    return f"{target_type}_{target_id}_{reporter_id}"


def save(data: dict) -> bool:
    """Enregistre le signalement. Retourne False s'il était déjà ouvert (rien n'est réécrit).
    Un ancien signalement classé ou résolu est rouvert : il compte à nouveau (MOD-13)."""
    ref = reports.document(report_id(data["targetType"], data["targetId"], data["reporterId"]))
    existing = ref.get()
    if existing.exists and existing.get("status") == "open":
        return False
    ref.set({**data, "status": "open", "resolvedBy": None, "resolvedAt": None, "resolution": None,
             "createdAt": firestore.SERVER_TIMESTAMP})
    return True


def open_reports(target_type: str, target_id: str) -> list[dict]:
    query = reports.where("targetType", "==", target_type).where("targetId", "==", target_id) \
        .where("status", "==", "open")
    return [{**doc.to_dict(), "id": doc.id} for doc in query.stream()]


def close(target_type: str, target_id: str, status: str, by: str, resolution: str) -> list[str]:
    """Passe tous les signalements ouverts de la cible à `status` (resolved ou dismissed).
    Retourne les uid des signaleurs, pour leur envoyer une notification."""
    reporters = []
    batch = db.batch()
    for report in open_reports(target_type, target_id):
        batch.update(reports.document(report["id"]), {
            "status": status, "resolvedBy": by, "resolvedAt": firestore.SERVER_TIMESTAMP, "resolution": resolution,
        })
        reporters.append(report["reporterId"])
    batch.commit()
    return reporters


def close_and_notify(target_type: str, target_id: str, status: str, by: str, resolution: str,
                     post_id: str | None = None, spot_id: str | None = None) -> int:
    """MOD-12 : ferme les signalements ouverts de la cible et envoie une notification
    report_resolved à chaque signaleur (sans le détail de l'action). Retourne leur nombre."""
    reporters = close(target_type, target_id, status, by, resolution)
    for reporter in reporters:
        notification_repository.notify(reporter, "report_resolved", None, post_id=post_id, spot_id=spot_id)
    return len(reporters)
