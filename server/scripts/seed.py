"""Remplit Firestore et Firebase Auth avec les données de démonstration (seed_data.py).

Par défaut, cible les ÉMULATEURS (tool/dev.sh) : refuse de tourner si
FIRESTORE_EMULATOR_HOST et FIREBASE_AUTH_EMULATOR_HOST ne sont pas définis.
Efface tout, puis écrit :
- un compte Auth par utilisateur, avec le même uid, l'e-mail <uid>@spotshare.test
  et le mot de passe TEST_PASSWORD ;
- tous les documents Firestore (spots, posts, commentaires, J'aime, notes, favoris,
  abonnements, conversations, notifications, propositions, signalements, journal).

    python scripts/seed.py           # émulateurs
    python scripts/seed.py --prod    # vraie base : demande une confirmation écrite
"""
import argparse
import math
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

SERVER_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(SERVER_DIR))
sys.path.insert(0, str(Path(__file__).resolve().parent))

import seed_data as data  # noqa: E402

PROD_CONFIRMATION = "EFFACER LA BASE DE PRODUCTION"
COLLECTIONS = ["spots", "posts", "users", "handles", "follows", "conversations", "editSuggestions", "reports",
               "auditLog", "settings"]
ISO = re.compile(r"^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$")


# ---------- Dates : la plus récente devient « maintenant » ----------

def _all_dates(value) -> list[str]:
    if isinstance(value, str):
        return [value] if ISO.match(value) else []
    if isinstance(value, dict):
        return [d for v in value.values() for d in _all_dates(v)]
    if isinstance(value, (list, tuple)):
        return [d for v in value for d in _all_dates(v)]
    return []


def _parse(iso: str) -> datetime:
    return datetime.strptime(iso, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc)


ALL_DATA = [data.USERS, data.SPOTS, data.POSTS, data.COMMENTS, data.CONVERSATIONS, data.MESSAGES,
            data.NOTIFICATIONS, data.EDIT_SUGGESTIONS, data.REPORTS, data.AUDIT_LOG]
SHIFT = datetime.now(timezone.utc).replace(microsecond=0) - max(_parse(d) for d in _all_dates(ALL_DATA))


def ts(iso: str | None) -> datetime | None:
    return _parse(iso) + SHIFT if iso else None


def _with_dates(document: dict, drop=("id", "mockId")) -> dict:
    """Copie du document : dates ISO converties (et décalées), clés techniques retirées."""
    result = {}
    for key, value in document.items():
        if key in drop:
            continue
        if isinstance(value, str) and ISO.match(value):
            value = ts(value)
        result[key] = value
    return result


# ---------- Valeurs calculées ----------

def rating_average(total: int, count: int) -> float:
    from entities.rating import average
    return average(total, count)


def rating_histogram(count: int, total: int) -> dict:
    """Répartition plausible des notes (1 à 5) dont la somme vaut ratingCount et ratingSum."""
    histogram = {k: 0 for k in range(1, 6)}
    if count == 0:
        return {str(k): 0 for k in histogram}
    mean = total / count
    weights = {k: math.exp(-abs(k - mean) * 1.5) for k in histogram}
    for k in histogram:
        histogram[k] = int(count * weights[k] / sum(weights.values()))
    histogram[round(mean)] += count - sum(histogram.values())
    diff = total - sum(k * n for k, n in histogram.items())
    while diff != 0:  # on déplace une voix d'un cran jusqu'à tomber juste
        if diff > 0:
            k = max(k for k in range(1, 5) if histogram[k] > 0)
            histogram[k], histogram[k + 1] = histogram[k] - 1, histogram[k + 1] + 1
            diff -= 1
        else:
            k = min(k for k in range(2, 6) if histogram[k] > 0)
            histogram[k], histogram[k - 1] = histogram[k] - 1, histogram[k - 1] + 1
            diff += 1
    return {str(k): n for k, n in histogram.items()}


def cover(posts: list[dict]) -> tuple[str | None, str | None]:
    """SPOT-25 : premier média du post visible le plus aimé (puis le plus récent)."""
    visible = sorted((p for p in posts if not p.get("hidden")),
                     key=lambda p: (p["likeCount"], p["createdAt"]), reverse=True)
    if not visible:
        return None, None
    media = visible[0]["media"][0]
    return (media["posterUrl"] if media["type"] == "video" else media["url"]), visible[0]["id"]


# ---------- Construction de tous les documents ----------

def build() -> dict[str, dict]:
    """Retourne {chemin du document: données}."""
    from entities.post import extract_hashtags

    docs: dict[str, dict] = {}
    users = {u["uid"]: u for u in data.USERS}

    for spot in data.SPOTS:
        posts = [p for p in data.POSTS if p["spotId"] == spot["id"]]
        cover_url, cover_post = cover(posts)
        docs[f"spots/{spot['id']}"] = {
            **_with_dates(spot),
            "authorName": users[spot["authorId"]]["displayName"],
            "ratingAverage": rating_average(spot["ratingSum"], spot["ratingCount"]),
            "ratingHistogram": rating_histogram(spot["ratingCount"], spot["ratingSum"]),
            "postCount": sum(not p.get("hidden") for p in posts),
            "coverUrl": cover_url,
            "coverPostId": cover_post,
            "status": "active",
            "mergedInto": None,
            "updatedAt": ts(spot["createdAt"]),
        }

    for post in data.POSTS:
        author = users[post["authorId"]]
        comments = data.COMMENTS.get(post["id"], [])
        docs[f"posts/{post['id']}"] = {
            "hidden": False, "hiddenBy": None, "hiddenAt": None,
            **_with_dates(post),
            "authorName": author["displayName"],
            "authorAvatarUrl": author["avatarUrl"],
            "hashtags": extract_hashtags(post["caption"]),
            "mentions": [],
            "commentCount": len(comments),
        }
        for comment in comments:
            commenter = users[comment["authorId"]]
            docs[f"posts/{post['id']}/comments/{comment['id']}"] = {
                **_with_dates(comment),
                "authorName": commenter["displayName"],
                "authorAvatarUrl": commenter["avatarUrl"],
                "mentions": [],
            }

    for uid, post_id in data.LIKES:
        docs[f"posts/{post_id}/likes/{uid}"] = {"createdAt": ts(_post(post_id)["createdAt"])}

    for uid, spot_id, value in data.RATINGS:
        docs[f"spots/{spot_id}/ratings/{uid}"] = {"value": value, "updatedAt": ts(_spot(spot_id)["createdAt"])}

    for user in data.USERS:
        uid = user["uid"]
        docs[f"users/{uid}"] = {
            "bio": "", "language": "fr", "themeMode": "system", "suspendedAt": None, "suspendedReason": None,
            **_with_dates(user, drop=("uid",)),
            "postCount": sum(p["authorId"] == uid and not p.get("hidden") for p in data.POSTS),
            "spotCount": sum(s["authorId"] == uid for s in data.SPOTS),
            "followerCount": sum(followed == uid for _, followed in data.FOLLOWS),
            "followingCount": sum(follower == uid for follower, _ in data.FOLLOWS),
        }
        docs[f"handles/{user['handle']}"] = {"uid": uid}
        for spot_id in data.FAVORITES.get(uid, []):
            docs[f"users/{uid}/favorites/{spot_id}"] = {"spotId": spot_id, "createdAt": ts(_spot(spot_id)["createdAt"])}
        for notification in data.NOTIFICATIONS.get(uid, []):
            docs[f"users/{uid}/notifications/{notification['id']}"] = {
                "actorId": None, "postId": None, "spotId": None, "text": None, "value": None,
                **_with_dates(notification),
            }

    for follower, followed in data.FOLLOWS:
        docs[f"follows/{follower}_{followed}"] = {"followerId": follower, "followedId": followed,
                                                  "createdAt": ts(users[follower]["createdAt"])}

    for conversation in data.CONVERSATIONS:
        messages = data.MESSAGES[conversation["id"]]
        last = messages[-1]
        preview = last.get("text", "")[:80] or ("Spot partagé" if "spotId" in last else "Post partagé")
        docs[f"conversations/{conversation['id']}"] = {
            "participants": conversation["participants"],
            "isGroup": len(conversation["participants"]) > 2,
            "name": conversation.get("name"),
            "createdBy": conversation["createdBy"],
            "lastReadAt": {uid: ts(at) for uid, at in conversation["lastReadAt"].items()},
            "lastMessage": {"preview": preview, "from": last["from"], "createdAt": ts(last["createdAt"])},
            "createdAt": ts(messages[0]["createdAt"]),
            "updatedAt": ts(last["createdAt"]),
        }
        for message in messages:
            docs[f"conversations/{conversation['id']}/messages/{message['id']}"] = _with_dates(message)

    for suggestion in data.EDIT_SUGGESTIONS:
        docs[f"editSuggestions/{suggestion['id']}"] = {
            "reviewedBy": None, "reviewedAt": None, "rejectReason": None, **_with_dates(suggestion),
        }

    for report in data.REPORTS:
        report_id = f"{report['targetType']}_{report['targetId']}_{report['reporterId']}"
        docs[f"reports/{report_id}"] = {
            "postId": None, "resolvedBy": None, "resolvedAt": None, "resolution": None, **_with_dates(report),
        }

    for entry in data.AUDIT_LOG:
        docs[f"auditLog/{entry['id']}"] = _with_dates(entry)

    docs["settings/moderation"] = dict(data.MODERATION_SETTINGS)
    return docs


def _post(post_id: str) -> dict:
    return next(p for p in data.POSTS if p["id"] == post_id)


def _spot(spot_id: str) -> dict:
    return next(s for s in data.SPOTS if s["id"] == spot_id)


# ---------- Écriture ----------

def wipe_emulators() -> None:
    """Vide les émulateurs Firestore et Auth (API REST propre aux émulateurs)."""
    import httpx
    project = os.environ.get("GCLOUD_PROJECT", "spotshare-dc95e")
    with httpx.Client(trust_env=False, timeout=30) as client:
        client.delete(f"http://{os.environ['FIRESTORE_EMULATOR_HOST']}/emulator/v1/projects/{project}"
                      "/databases/(default)/documents").raise_for_status()
        client.delete(f"http://{os.environ['FIREBASE_AUTH_EMULATOR_HOST']}/emulator/v1/projects/{project}"
                      "/accounts").raise_for_status()


def wipe_firestore(db) -> None:
    """Production : supprime les collections une par une."""
    for name in COLLECTIONS:
        db.recursive_delete(db.collection(name))


def create_auth_users() -> None:
    from firebase_admin import auth
    for user in data.USERS:
        try:
            auth.delete_user(user["uid"])
        except auth.UserNotFoundError:
            pass
        auth.create_user(uid=user["uid"], email=f"{user['uid']}@{data.EMAIL_DOMAIN}", password=data.TEST_PASSWORD,
                         display_name=user["displayName"], photo_url=user["avatarUrl"], email_verified=True)


def write(db, docs: dict[str, dict]) -> None:
    paths = list(docs)
    for start in range(0, len(paths), 400):  # un lot Firestore = 500 écritures au plus
        batch = db.batch()
        for path in paths[start:start + 400]:
            batch.set(db.document(path), docs[path])
        batch.commit()


def seed_emulators() -> int:
    """Utilisé par tool/dev.sh et par les tests. Retourne le nombre de documents écrits."""
    require_emulators()
    from firebase import db
    wipe_emulators()
    create_auth_users()
    docs = build()
    write(db, docs)
    return len(docs)


def _swap(token: str, new_uid: str) -> str:
    """Remplace l'uid de démo « me » dans un identifiant composé (ex. follows me_lea, dm_lea_me)."""
    parts = [new_uid if p == "me" else p for p in token.split("_")]
    if parts[0] == "dm" and len(parts) == 3:  # conversation à deux : dm_<uidMin>_<uidMax> (MSG-01)
        parts = ["dm", *sorted(parts[1:])]
    return "_".join(parts)


def remap_me(value, new_uid: str):
    """Remplace partout l'utilisateur de démo « me » par un vrai compte (valeurs, clés et listes)."""
    if isinstance(value, str):
        return new_uid if value == "me" else value
    if isinstance(value, list):
        return [remap_me(v, new_uid) for v in value]
    if isinstance(value, dict):
        return {(new_uid if k == "me" else k): remap_me(v, new_uid) for k, v in value.items()}
    return value


def build_for(new_uid: str) -> dict[str, dict]:
    """Données de démo où « me » (Elias, admin) devient le compte réel `new_uid`."""
    docs = {}
    for path, document in build().items():
        new_path = "/".join(_swap(segment, new_uid) for segment in path.split("/"))
        docs[new_path] = remap_me(document, new_uid)
    return docs


def require_emulators() -> None:
    if not (os.environ.get("FIRESTORE_EMULATOR_HOST") and os.environ.get("FIREBASE_AUTH_EMULATOR_HOST")):
        sys.exit("Refusé : FIRESTORE_EMULATOR_HOST et FIREBASE_AUTH_EMULATOR_HOST doivent pointer vers les "
                 "émulateurs (lancez tool/dev.sh). Pour la vraie base, utilisez --prod.")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--prod", action="store_true", help="écrire dans la VRAIE base (confirmation demandée)")
    parser.add_argument("--as-uid", help="avec --prod : uid d'un vrai compte qui remplace l'utilisateur de démo "
                                         "« me » ; aucun compte de test n'est alors créé dans Firebase Auth")
    args = parser.parse_args()
    os.chdir(SERVER_DIR)  # .env et service-account.json sont relatifs à server/
    os.environ.setdefault("PUBLIC_URL", "http://127.0.0.1:8000")

    if not args.prod:
        count = seed_emulators()
        print(f"Émulateurs remplis : {count} documents, {len(data.USERS)} comptes "
              f"(<uid>@{data.EMAIL_DOMAIN}, mot de passe dans scripts/seed_data.py).")
        return

    if os.environ.get("FIRESTORE_EMULATOR_HOST") or os.environ.get("FIREBASE_AUTH_EMULATOR_HOST"):
        sys.exit("Refusé : --prod avec des variables d'émulateur définies. Retirez-les d'abord.")
    print("ATTENTION : toutes les données de la base de PRODUCTION vont être effacées puis remplacées.")
    if input(f'Tapez « {PROD_CONFIRMATION} » pour continuer : ').strip() != PROD_CONFIRMATION:
        sys.exit("Annulé.")
    from firebase import db
    wipe_firestore(db)
    if args.as_uid:
        # Pas de comptes à mot de passe connu en production : les autres utilisateurs
        # de démo n'existent que comme profils.
        docs = build_for(args.as_uid)
    else:
        create_auth_users()
        docs = build()
    write(db, docs)
    print(f"Production remplie : {len(docs)} documents.")


if __name__ == "__main__":
    main()
