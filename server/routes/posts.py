"""Création, modification, suppression des posts et J'aime.

La lecture des posts ne passe pas par l'API : l'app lit Firestore directement,
toujours avec where('hidden', '==', false) (SEC-15).
"""
from fastapi import APIRouter, Response

import storage
from auth import ActiveUser, CurrentUser
from entities.post import PostCreate, PostUpdate, extract_handles, extract_hashtags
from errors import forbidden, not_found
from repositories import (audit_repository, notification_repository, post_repository, report_repository,
                          spot_repository, user_repository)

router = APIRouter(prefix="/posts", tags=["Posts"])


def find_visible_post(post_id: str, user: CurrentUser) -> dict:
    """Le post, ou 404 s'il n'existe pas ou s'il est masqué (sauf pour son auteur et les modérateurs)."""
    post = post_repository.find_by_id(post_id)
    if post is None or (post.get("hidden") and post["authorId"] != user.uid and not user.is_moderator):
        raise not_found("Post")
    return post


def _caption_fields(caption: str, user: CurrentUser) -> dict:
    """Hashtags et mentions extraits de la légende (POST-13, POST-14)."""
    return {
        "caption": caption,
        "hashtags": extract_hashtags(caption),
        "mentions": user_repository.uids_for_handles(extract_handles(caption), exclude=user.uid),
    }


@router.post("", status_code=201)
def create_post(user: ActiveUser, post: PostCreate, response: Response) -> dict:
    post_id = str(post.id)
    existing = post_repository.find_by_id(post_id)
    if existing is not None:
        response.status_code = 200  # déjà synchronisé : on ne recrée pas
        return {"id": post_id, "spotId": existing["spotId"]}

    spot = spot_repository.find_by_id(post.spot_id)
    if spot is not None and spot.get("status") == "merged":  # POST-02 : rattaché au spot conservé
        spot = spot_repository.find_by_id(spot["mergedInto"])
    if spot is None:
        raise not_found("Spot")
    urls = [url for media in post.media for url in media.urls()]
    if not all(storage.is_owned_by(url, user.uid) for url in urls):
        raise forbidden("Vous ne pouvez utiliser que vos propres médias", "not_owner")

    fields = _caption_fields(post.caption, user)
    created = post_repository.create(post_id, {
        **fields,
        "spotId": spot["id"],
        "authorId": user.uid,
        "authorName": user.name,
        "authorAvatarUrl": user.picture,
        "media": [media.model_dump(by_alias=True, exclude_none=True) for media in post.media],
        "likeCount": 0,
        "commentCount": 0,
        "hidden": False,
        "hiddenBy": None,
        "hiddenAt": None,
    })
    if not created:
        response.status_code = 200
        return {"id": post_id, "spotId": spot["id"]}
    spot_repository.refresh_posts(spot["id"])
    user_repository.refresh_counters(user.uid)
    notification_repository.notify_mentions(fields["mentions"], user.uid, post_id, post.caption)
    return {"id": post_id, "spotId": spot["id"]}


@router.patch("/{post_id}")
def update_post(user: ActiveUser, post_id: str, body: PostUpdate) -> dict:
    """POST-08 : l'auteur modifie la légende seulement."""
    post = post_repository.find_by_id(post_id)
    if post is None:
        raise not_found("Post")
    if post["authorId"] != user.uid:
        raise forbidden("Seul l'auteur peut modifier ce post", "not_owner")
    fields = _caption_fields(body.caption, user)
    post_repository.update(post_id, fields)
    new_mentions = [uid for uid in fields["mentions"] if uid not in post.get("mentions", [])]
    notification_repository.notify_mentions(new_mentions, user.uid, post_id, body.caption)
    return {"id": post_id}


@router.delete("/{post_id}", status_code=204)
def delete_post(user: ActiveUser, post_id: str) -> None:
    """POST-07 : par l'auteur ou un modérateur (journal delete_post)."""
    post = post_repository.find_by_id(post_id)
    if post is None:
        raise not_found("Post")
    is_author = post["authorId"] == user.uid
    if not is_author and not user.is_moderator:
        raise forbidden("Seul l'auteur ou un modérateur peut supprimer ce post", "not_owner")
    post_repository.delete(post)
    if not is_author:
        audit_repository.log(user.uid, "delete_post", "post", post_id, {"spotId": post["spotId"]})
        report_repository.close_and_notify("post", post_id, "resolved", user.uid, "delete_post",
                                           spot_id=post["spotId"])
    spot_repository.refresh_posts(post["spotId"])
    user_repository.refresh_counters(post["authorId"])


def _set_like(user: CurrentUser, post_id: str, liked: bool) -> dict:
    post = find_visible_post(post_id, user)
    result = post_repository.set_like(post_id, user.uid, liked)
    if result is None:
        raise not_found("Post")
    changed, like_count = result
    if changed:
        spot_repository.refresh_posts(post["spotId"])  # la couverture suit le post le plus aimé
        if liked:  # NOTIF-05 : id déterministe, pas de doublon
            notification_repository.notify(post["authorId"], "like", user.uid,
                                           notif_id=f"like_{user.uid}_{post_id}", post_id=post_id)
    return {"liked": liked, "likeCount": like_count}


@router.put("/{post_id}/like")
def like_post(user: ActiveUser, post_id: str) -> dict:
    return _set_like(user, post_id, True)


@router.delete("/{post_id}/like")
def unlike_post(user: ActiveUser, post_id: str) -> dict:
    return _set_like(user, post_id, False)
