"""COM-08 à COM-12 : commentaires sur les posts."""
from tests.conftest import headers


def test_com_08_creation_et_notification(client, db):
    before = db.document("posts/p2").get().get("commentCount")
    assert client.post("/posts/p2/comments", json={"text": "   "}, headers=headers("tom")).status_code == 422
    assert client.post("/posts/p2/comments", json={"text": "x" * 501}, headers=headers("tom")).status_code == 422
    response = client.post("/posts/p2/comments", json={"text": " Trop bon @elias "}, headers=headers("tom"))
    assert response.status_code == 201
    comment = db.document(f"posts/p2/comments/{response.json()['id']}").get().to_dict()
    assert comment["text"] == "Trop bon @elias" and comment["mentions"] == ["me"] and comment["authorName"] == "Tom Leroy"
    assert db.document("posts/p2").get().get("commentCount") == before + 1
    notifications = db.collection("users/sarah/notifications").where("type", "==", "comment").stream()
    assert any(n.get("postId") == "p2" for n in notifications)
    assert client.post("/posts/inconnu/comments", json={"text": "ok"}, headers=headers("tom")).status_code == 404


def test_com_11_droits_de_suppression(client, db):
    def comment():
        return client.post("/posts/p2/comments", json={"text": "à supprimer"}, headers=headers("tom")).json()["id"]

    first, second, third = comment(), comment(), comment()
    count = db.document("posts/p2").get().get("commentCount")

    refused = client.delete(f"/posts/p2/comments/{first}", headers=headers("nina"))
    assert refused.status_code == 403 and refused.json()["code"] == "not_owner"
    assert client.delete(f"/posts/p2/comments/{first}", headers=headers("tom")).status_code == 204     # son auteur
    assert client.delete(f"/posts/p2/comments/{second}", headers=headers("sarah")).status_code == 204  # auteur du post
    assert client.delete(f"/posts/p2/comments/{third}", headers=headers("lea")).status_code == 204     # modératrice
    assert client.delete(f"/posts/p2/comments/{third}", headers=headers("lea")).status_code == 404
    assert db.document("posts/p2").get().get("commentCount") == count - 3

    audit = db.collection("auditLog").where("action", "==", "delete_comment").where("targetId", "==", third).stream()
    assert len(list(audit)) == 1


def test_com_13_suspendu(client):
    response = client.post("/posts/p2/comments", json={"text": "promo"}, headers=headers("spam"))
    assert response.status_code == 403 and response.json() == {"detail": "Compte suspendu", "code": "suspended"}
