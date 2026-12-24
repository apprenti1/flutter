"""Accès Firestore pour les abonnements : follows/{followerId}_{followedId}.

Les compteurs followingCount (du suiveur) et followerCount (du suivi) changent
dans la même transaction, seulement si le document est vraiment créé ou supprimé.
"""
from firebase_admin import firestore

from firebase import db

follows = db.collection("follows")
users = db.collection("users")


def set_follow(follower: str, followed: str, following: bool) -> tuple[bool, int]:
    """Retourne (l'abonnement a changé ?, nouveau followerCount du suivi)."""
    follow_ref = follows.document(f"{follower}_{followed}")
    follower_ref, followed_ref = users.document(follower), users.document(followed)

    @firestore.transactional
    def run(transaction):
        exists = follow_ref.get(transaction=transaction).exists
        followed_profile = followed_ref.get(transaction=transaction)
        count = followed_profile.to_dict().get("followerCount", 0)
        if following == exists:
            return False, count
        delta = 1 if following else -1
        if following:
            transaction.set(follow_ref, {
                "followerId": follower, "followedId": followed, "createdAt": firestore.SERVER_TIMESTAMP,
            })
        else:
            transaction.delete(follow_ref)
        transaction.update(followed_ref, {"followerCount": count + delta})
        transaction.update(follower_ref, {"followingCount": firestore.Increment(delta)})
        return True, count + delta

    return run(db.transaction())
