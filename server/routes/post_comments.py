"""Ajout et suppression de commentaires sur un post (v2)."""
from fastapi import APIRouter

from auth import ActiveUser
from entities.comment import CommentCreate
from entities.post import extract_handles
from errors import forbidden, not_found
from repositories import audit_repository, comment_repository, notification_repository, report_repository, \
    user_repository
from routes.posts import find_visible_post

router = APIRouter(prefix="/posts/{post_id}/comments", tags=["Commentaires"])


@router.post("", status_code=201)
def create_comment(user: ActiveUser, post_id: str, comment: CommentCreate) -> dict:
    post = find_visible_post(post_id, user)
    mentions = user_repository.uids_for_handles(extract_handles(comment.text), exclude=user.uid)
    comment_id = comment_repository.create_on_post(post_id, {
        **comment.to_firestore(user.uid, user.name, user.picture), "mentions": mentions,
    })
    notification_repository.notify(post["authorId"], "comment", user.uid, post_id=post_id, text=comment.text[:100])
    notification_repository.notify_mentions([uid for uid in mentions if uid != post["authorId"]],
                                            user.uid, post_id, comment.text)
    return {"id": comment_id}


@router.delete("/{comment_id}", status_code=204)
def delete_comment(user: ActiveUser, post_id: str, comment_id: str) -> None:
    """COM-11 : l'auteur du commentaire, l'auteur du post (décision 19) ou un modérateur."""
    post = find_visible_post(post_id, user)
    comment = comment_repository.find_on_post(post_id, comment_id)
    if comment is None:
        raise not_found("Commentaire")
    allowed = user.uid in (comment["authorId"], post["authorId"])
    if not allowed and not user.is_moderator:
        raise forbidden("Vous ne pouvez pas supprimer ce commentaire", "not_owner")
    comment_repository.delete_on_post(post_id, comment_id)
    if not allowed:  # suppression par un modérateur : journal et signalements
        audit_repository.log(user.uid, "delete_comment", "comment", comment_id,
                             {"postId": post_id, "text": comment["text"][:100]})
        report_repository.close_and_notify("comment", comment_id, "resolved", user.uid, "delete_comment",
                                           post_id=post_id)
