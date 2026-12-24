"""Réglages de modération : settings/moderation."""
from firebase import db

DEFAULT_AUTO_HIDE_THRESHOLD = 3  # décision 14

moderation_ref = db.collection("settings").document("moderation")


def auto_hide_threshold() -> int:
    snapshot = moderation_ref.get()
    if not snapshot.exists:
        return DEFAULT_AUTO_HIDE_THRESHOLD
    return snapshot.to_dict().get("autoHideThreshold", DEFAULT_AUTO_HIDE_THRESHOLD)


def set_auto_hide_threshold(value: int) -> None:
    moderation_ref.set({"autoHideThreshold": value}, merge=True)
