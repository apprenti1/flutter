"""Back-office, modération du contenu : propositions, posts, signalements, fusion de spots.

Réservé aux modérateurs et aux admins (403 code "forbidden_role" sinon). Chaque
action écrit une ligne dans le journal d'audit (MOD-16).
"""
import math

from fastapi import APIRouter, HTTPException

from auth import Moderator
from entities.moderation import MergeRequest
from entities.report import ReportTarget
from entities.suggestion import RejectRequest
from errors import not_found
from repositories import (audit_repository, notification_repository, post_repository, report_repository,
                          spot_repository, suggestion_repository, user_repository)

router = APIRouter(prefix="/admin", tags=["Back-office : modération"])


# ---------- Propositions de modification (MOD-04, MOD-05) ----------

def _pending_suggestion(suggestion_id: str) -> dict:
    suggestion = suggestion_repository.find_by_id(suggestion_id)
    if suggestion is None:
        raise not_found("Proposition")
    if suggestion["status"] != "pending":
        raise HTTPException(status_code=409, detail="Proposition déjà traitée")
    return suggestion


@router.post("/suggestions/{suggestion_id}/approve")
def approve_suggestion(user: Moderator, suggestion_id: str) -> dict:
    suggestion = _pending_suggestion(suggestion_id)
    result = suggestion_repository.approve(suggestion_id, user.uid)
    if result == "conflict":
        raise HTTPException(status_code=409, detail="La fiche a changé depuis la proposition")
    if result == "spot_missing":
        raise HTTPException(status_code=409, detail="Le spot n'existe plus ou a été fusionné")
    if result == "not_pending":
        raise HTTPException(status_code=409, detail="Proposition déjà traitée")
    notification_repository.notify(suggestion["authorId"], "edit_approved", user.uid, spot_id=suggestion["spotId"])
    audit_repository.log(user.uid, "approve_edit", "spot", suggestion["spotId"], {"suggestionId": suggestion_id})
    return {"id": suggestion_id, "status": "approved"}


@router.post("/suggestions/{suggestion_id}/reject")
def reject_suggestion(user: Moderator, suggestion_id: str, body: RejectRequest) -> dict:
    suggestion = _pending_suggestion(suggestion_id)
    suggestion_repository.reject(suggestion_id, user.uid, body.reason)
    notification_repository.notify(suggestion["authorId"], "edit_rejected", user.uid,
                                   spot_id=suggestion["spotId"], text=body.reason)
    audit_repository.log(user.uid, "reject_edit", "spot", suggestion["spotId"],
                         {"suggestionId": suggestion_id, "reason": body.reason})
    return {"id": suggestion_id, "status": "rejected"}


# ---------- Posts : masquer / réafficher (MOD-12, MOD-13) ----------

def _set_hidden(user, post_id: str, hidden: bool) -> dict:
    post = post_repository.find_by_id(post_id)
    if post is None:
        raise not_found("Post")
    post_repository.set_hidden(post_id, hidden, user.uid)
    if hidden:
        report_repository.close_and_notify("post", post_id, "resolved", user.uid, "hide_post", post_id=post_id)
    else:
        # Les signalements ouverts sont classés : seuls les nouveaux comptent pour un futur masquage
        report_repository.close_and_notify("post", post_id, "dismissed", user.uid, "unhide_post", post_id=post_id)
    audit_repository.log(user.uid, "hide_post" if hidden else "unhide_post", "post", post_id,
                         {"spotId": post["spotId"]})
    spot_repository.refresh_posts(post["spotId"])
    user_repository.refresh_counters(post["authorId"])
    return {"id": post_id, "hidden": hidden}


@router.post("/posts/{post_id}/hide")
def hide_post(user: Moderator, post_id: str) -> dict:
    return _set_hidden(user, post_id, True)


@router.post("/posts/{post_id}/unhide")
def unhide_post(user: Moderator, post_id: str) -> dict:
    return _set_hidden(user, post_id, False)


# ---------- Signalements : classer sans suite ou marquer résolus ----------

@router.post("/reports/dismiss")
def dismiss_reports(user: Moderator, target: ReportTarget) -> dict:
    count = report_repository.close_and_notify(target.target_type.value, target.target_id, "dismissed",
                                               user.uid, "dismiss_report")
    audit_repository.log(user.uid, "dismiss_report", target.target_type.value, target.target_id, {"count": count})
    return {"dismissed": count}


@router.post("/reports/resolve")
def resolve_reports(user: Moderator, target: ReportTarget) -> dict:
    """Marque résolus les signalements d'une cible déjà corrigée (ex. spot modifié)."""
    count = report_repository.close_and_notify(target.target_type.value, target.target_id, "resolved",
                                               user.uid, "resolve_report")
    audit_repository.log(user.uid, "resolve_report", target.target_type.value, target.target_id, {"count": count})
    return {"resolved": count}


# ---------- Fusion de spots (MOD-15) ----------

def _distance_m(a: dict, b: dict) -> float:
    """Distance de Haversine en mètres (comme distanceKm de data.js)."""
    rad = math.radians
    d_lat, d_lng = rad(b["lat"] - a["lat"]), rad(b["lng"] - a["lng"])
    h = math.sin(d_lat / 2) ** 2 + math.cos(rad(a["lat"])) * math.cos(rad(b["lat"])) * math.sin(d_lng / 2) ** 2
    return 2 * 6371000 * math.asin(math.sqrt(h))


@router.post("/spots/{spot_id}/merge")
def merge_spots(user: Moderator, spot_id: str, body: MergeRequest) -> dict:
    if spot_id == body.target_id:
        raise HTTPException(status_code=422, detail="Un spot ne peut pas être fusionné avec lui-même")
    source, target = spot_repository.find_by_id(spot_id), spot_repository.find_by_id(body.target_id)
    if source is None or target is None:
        raise not_found("Spot")
    if source.get("status") != "active" or target.get("status") != "active":
        raise HTTPException(status_code=409, detail="Un des deux spots est déjà fusionné")

    moved = spot_repository.merge(spot_id, body.target_id)
    suggestion_repository.close_pending_for_spot(spot_id, "spot_merged")
    report_repository.close_and_notify("spot", spot_id, "resolved", user.uid, "merge_spots", spot_id=body.target_id)
    audit_repository.log(user.uid, "merge_spots", "spot", spot_id, {"into": body.target_id, "movedPosts": moved})
    user_repository.refresh_counters(source["authorId"])
    # Décision 28 : l'app avertit avant la fusion si les spots sont à plus de 200 m
    distance = round(_distance_m(source["location"], target["location"]))
    return {"into": body.target_id, "movedPosts": moved, "distanceM": distance}
