"""Signalement d'un post, d'un commentaire, d'un spot ou d'un utilisateur (MOD-08 à MOD-10)."""
from fastapi import APIRouter, HTTPException, Response

from auth import ActiveUser
from entities.report import ReportCreate
from errors import not_found
from repositories import (audit_repository, comment_repository, post_repository, report_repository,
                          settings_repository, spot_repository, user_repository)

router = APIRouter(prefix="/reports", tags=["Signalements"])


def _target_author(report: ReportCreate) -> str:
    """L'auteur de la cible (404 si elle n'existe pas)."""
    if report.target_type == "post":
        target = post_repository.find_by_id(report.target_id)
    elif report.target_type == "comment":
        target = comment_repository.find_on_post(report.post_id, report.target_id)
    elif report.target_type == "spot":
        target = spot_repository.find_by_id(report.target_id)
    else:
        target = user_repository.find_by_id(report.target_id)
        if target is not None:
            return report.target_id
    if target is None:
        raise not_found("Cible du signalement")
    return target["authorId"]


@router.post("", status_code=201)
def create_report(user: ActiveUser, report: ReportCreate, response: Response) -> dict:
    if _target_author(report) == user.uid:
        raise HTTPException(status_code=422, detail="Vous ne pouvez pas signaler votre propre contenu")

    created = report_repository.save({
        "targetType": report.target_type.value,
        "targetId": report.target_id,
        "postId": report.post_id,
        "reporterId": user.uid,
        "reason": report.reason.value,
        "details": report.details,
    })
    if not created:
        response.status_code = 200  # déjà signalé par cette personne : compté une seule fois
    report_id = report_repository.report_id(report.target_type.value, report.target_id, user.uid)
    return {"id": report_id, "autoHidden": created and _auto_hide(report)}


def _auto_hide(report: ReportCreate) -> bool:
    """MOD-10 : masque un post quand il atteint le seuil de signaleurs distincts (décision 14)."""
    if report.target_type != "post":
        return False
    threshold = settings_repository.auto_hide_threshold()
    post = post_repository.find_by_id(report.target_id)
    if threshold == 0 or post.get("hidden"):
        return False
    if len(report_repository.open_reports("post", report.target_id)) < threshold:
        return False
    post_repository.set_hidden(report.target_id, True, "auto")
    audit_repository.log("system", "auto_hide_post", "post", report.target_id, {"threshold": threshold})
    spot_repository.refresh_posts(post["spotId"])
    user_repository.refresh_counters(post["authorId"])
    return True
