"""POST-01 à POST-14 : création, J'aime, suppression des posts."""
import uuid

from tests.conftest import MP4, headers, upload


def test_post_01_creation_idempotente(client, db):
    tom = headers("tom")
    media = upload(client, tom)
    post_id = str(uuid.uuid4())
    body = {"id": post_id, "spotId": "s5", "media": [media], "caption": "  Golden #Hour à #paris #hour avec @elias  "}

    response = client.post("/posts", json=body, headers=tom)
    assert response.status_code == 201
    assert response.json() == {"id": post_id, "spotId": "s5"}
    assert client.post("/posts", json=body, headers=tom).status_code == 200  # renvoi hors-ligne

    post = db.document(f"posts/{post_id}").get().to_dict()
    assert post["caption"] == "Golden #Hour à #paris #hour avec @elias"
    assert post["hashtags"] == ["hour", "paris"] and post["mentions"] == ["me"]
    assert post["likeCount"] == 0 and post["hidden"] is False and post["authorName"] == "Tom Leroy"
    assert db.document("spots/s5").get().get("postCount") == 2
    mentions = db.collection("users/me/notifications").where("type", "==", "mention").where("postId", "==", post_id)
    assert len(list(mentions.stream())) == 1


def test_post_03_validation_des_medias(client):
    tom = headers("tom")
    image = upload(client, tom)

    def create(**changes):
        return client.post("/posts", json={"spotId": "s5", "media": [image], **changes}, headers=tom)

    assert create(media=[]).status_code == 422
    assert create(media=[image] * 11).status_code == 422
    assert create(media=[image] * 10).status_code == 201
    assert create(caption="x" * 2201).status_code == 422
    assert create(caption="x" * 2200).status_code == 201
    assert create(media=[{"type": "image", "url": "https://picsum.photos/x.jpg"}]).status_code == 422
    assert create(media=[{**image, "type": "video"}]).status_code == 422
    assert create(spotId="inconnu").status_code == 404

    lea_image = upload(client, headers("lea"))
    foreign = create(media=[lea_image])
    assert foreign.status_code == 403 and foreign.json()["code"] == "not_owner"

    video = upload(client, tom, MP4, "v.mp4", durationSec="12")
    assert create(media=[video]).status_code == 422  # pas de poster
    assert create(media=[{**video, "posterUrl": image["url"]}]).status_code == 201


def test_post_10_j_aime_compteurs_et_notification(client, db):
    assert db.document("posts/p7").get().get("likeCount") == 214

    def like(uid, method):
        response = client.request(method, "/posts/p7/like", headers=headers(uid))
        assert response.status_code == 200
        return response.json()["likeCount"]

    assert like("sarah", "PUT") == 215
    assert like("sarah", "PUT") == 215
    assert like("tom", "PUT") == 216
    assert like("sarah", "DELETE") == 215
    assert like("sarah", "DELETE") == 215
    assert client.put("/posts/inconnu/like", headers=headers("sarah")).status_code == 404

    notification = db.document("users/me/notifications/like_tom_p7").get().to_dict()
    assert notification["type"] == "like" and notification["read"] is False and notification["postId"] == "p7"
    # Aimer son propre post : autorisé, sans notification
    client.put("/posts/p7/like", headers=headers("me"))
    assert not db.document("users/me/notifications/like_me_p7").get().exists


def test_post_12_post_masque_introuvable_sauf_auteur_et_moderateur(client):
    assert client.put("/posts/p17/like", headers=headers("tom")).status_code == 404
    assert client.post("/posts/p17/comments", json={"text": "ok"}, headers=headers("tom")).status_code == 404
    assert client.put("/posts/p17/like", headers=headers("lea")).status_code == 200


def test_spot_25_couverture_suit_le_post_le_plus_aime(client, db):
    # s3 : p3 (1520 J'aime, vidéo) est la couverture ; masquer p3 -> graff2 (p11)
    assert db.document("spots/s3").get().get("coverUrl").endswith("/graff1/1080/1350")
    assert client.post("/admin/posts/p3/hide", headers=headers("lea")).status_code == 200
    spot = db.document("spots/s3").get().to_dict()
    assert spot["coverUrl"].endswith("/graff2/1080/1350") and spot["postCount"] == 1
    assert client.post("/admin/posts/p3/unhide", headers=headers("lea")).status_code == 200
    assert db.document("spots/s3").get().get("coverUrl").endswith("/graff1/1080/1350")


def test_post_07_suppression(client, db):
    tom = headers("tom")
    post_id = client.post("/posts", json={"spotId": "s9", "media": [upload(client, tom)]}, headers=tom).json()["id"]
    assert db.document("spots/s9").get().get("postCount") == 2
    response = client.delete(f"/posts/{post_id}", headers=headers("nina"))
    assert response.status_code == 403 and response.json()["code"] == "not_owner"
    assert client.delete(f"/posts/{post_id}", headers=tom).status_code == 204
    assert not db.document(f"posts/{post_id}").get().exists
    assert db.document("spots/s9").get().get("postCount") == 1
    assert client.delete(f"/posts/{post_id}", headers=tom).status_code == 404


def test_post_08_modifier_la_legende(client, db):
    assert client.patch("/posts/p9", json={"caption": "x"}, headers=headers("nina")).status_code == 403
    assert client.patch("/posts/p9", json={"caption": "Voiliers #luxembourg"}, headers=headers("tom")).status_code == 200
    assert db.document("posts/p9").get().get("hashtags") == ["luxembourg"]
