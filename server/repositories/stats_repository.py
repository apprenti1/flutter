"""Statistiques du tableau de bord du back-office (BO-02 à BO-04).

Les volumes d'un projet d'école sont petits : on lit les collections et on
compte en Python, ce qui reste simple à expliquer.
"""
from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

from firebase import db

PARIS = ZoneInfo("Europe/Paris")


def _count(query) -> int:
    return query.count().get()[0][0].value


def _day(timestamp) -> str | None:
    return timestamp.astimezone(PARIS).date().isoformat() if timestamp else None


def stats() -> dict:
    posts = [doc.to_dict() for doc in db.collection("posts").stream()]
    users = [doc.to_dict() for doc in db.collection("users").stream()]
    spots = [{**doc.to_dict(), "id": doc.id}
             for doc in db.collection("spots").where("status", "==", "active").stream()]

    open_reports = [doc.to_dict() for doc in db.collection("reports").where("status", "==", "open").stream()]
    kpis = {
        "users": len(users),
        "spots": len(spots),
        "posts": len(posts),  # masqués compris
        "videoPosts": sum(any(m.get("type") == "video" for m in p.get("media", [])) for p in posts),
        "openReports": len(open_reports),
        "openReportTargets": len({(r["targetType"], r["targetId"]) for r in open_reports}),  # groupés par cible
        "pendingSuggestions": _count(db.collection("editSuggestions").where("status", "==", "pending")),
    }

    # Activité des 14 derniers jours (heure de Paris), jours sans activité = 0
    today = datetime.now(PARIS).date()
    days = [(today - timedelta(days=offset)).isoformat() for offset in range(13, -1, -1)]
    activity = {day: {"date": day, "posts": 0, "users": 0} for day in days}
    for post in posts:
        day = _day(post.get("createdAt"))
        if day in activity:
            activity[day]["posts"] += 1
    for user in users:
        day = _day(user.get("createdAt"))
        if day in activity:
            activity[day]["users"] += 1

    # Top des spots : postCount puis ratingCount décroissants
    spots.sort(key=lambda s: (s.get("postCount", 0), s.get("ratingCount", 0)), reverse=True)
    top = [{
        "id": s["id"], "title": s["title"], "category": s["category"],
        "postCount": s.get("postCount", 0), "ratingCount": s.get("ratingCount", 0),
        "ratingAverage": s.get("ratingAverage", 0), "coverUrl": s.get("coverUrl"),
    } for s in spots[:5]]

    return {"kpis": kpis, "activity14d": list(activity.values()), "topSpots": top}
