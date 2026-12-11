"""Ajout et suppression de commentaires sur un spot."""
from fastapi import APIRouter, HTTPException

from auth import User
from entities.comment import CommentCreate
from repositories import comment_repository, spot_repository

router = APIRouter(prefix="/spots/{spot_id}/comments", tags=["Commentaires"])


@router.post("", status_code=201)
def create_comment(user: User, spot_id: str, comment: CommentCreate) -> dict:
    if spot_repository.find_by_id(spot_id) is None:
        raise HTTPException(status_code=404, detail="Spot introuvable")
    comment_id = comment_repository.create(spot_id, comment.to_firestore(user.uid, user.name, user.picture))
    return {"id": comment_id}


@router.delete("/{comment_id}", status_code=204)
def delete_comment(user: User, spot_id: str, comment_id: str) -> None:
    comment = comment_repository.find_by_id(spot_id, comment_id)
    if comment is None:
        raise HTTPException(status_code=404, detail="Commentaire introuvable")
    if comment["authorId"] != user.uid:
        raise HTTPException(status_code=403, detail="Seul l'auteur peut supprimer ce commentaire")
    comment_repository.delete(spot_id, comment_id)
