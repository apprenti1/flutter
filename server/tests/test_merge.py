"""MOD-15 : fusion de s10 dans s6 (vecteur §5.4.3)."""
from tests.conftest import headers, upload


def test_mod_15_fusion_s10_dans_s6(client, db):
    # Favoris : tom a les deux spots, nina seulement s10
    for uid, spot_id in (("tom", "s6"), ("tom", "s10"), ("nina", "s10")):
        db.document(f"users/{uid}/favorites/{spot_id}").set({"spotId": spot_id, "createdAt": None})

    refused = client.post("/admin/spots/s10/merge", json={"targetId": "s6"}, headers=headers("tom"))
    assert refused.status_code == 403 and refused.json()["code"] == "forbidden_role"
    assert client.post("/admin/spots/s10/merge", json={"targetId": "s10"}, headers=headers("lea")).status_code == 422
    assert client.post("/admin/spots/s10/merge", json={"targetId": "inconnu"}, headers=headers("lea")).status_code == 404

    response = client.post("/admin/spots/s10/merge", json={"targetId": "s6"}, headers=headers("lea"))
    assert response.status_code == 200
    assert response.json() == {"into": "s6", "movedPosts": 1, "distanceM": 403}

    s6, s10 = db.document("spots/s6").get().to_dict(), db.document("spots/s10").get().to_dict()
    assert (s6["postCount"], s6["ratingCount"], s6["ratingSum"], s6["ratingAverage"]) == (3, 216, 971, 4.5)
    assert sum(s6["ratingHistogram"].values()) == 216
    assert s6["coverPostId"] == "p6" and s6["coverUrl"].endswith("/canal1/1080/1350")
    assert s10["status"] == "merged" and s10["mergedInto"] == "s6"
    assert db.document("posts/p10").get().get("spotId") == "s6"

    assert db.document("reports/spot_s10_nina").get().get("status") == "resolved"
    resolved = db.collection("users/nina/notifications").where("type", "==", "report_resolved").stream()
    assert any(n.get("spotId") == "s6" for n in resolved)
    audit = list(db.collection("auditLog").where("action", "==", "merge_spots").stream())
    assert audit[0].get("details") == {"into": "s6", "movedPosts": 1}

    assert not db.document("users/tom/favorites/s10").get().exists
    assert db.document("users/tom/favorites/s6").get().exists
    assert db.document("users/nina/favorites/s6").get().get("spotId") == "s6"

    # Une seconde fusion, ou une fusion vers un spot fusionné : 409
    assert client.post("/admin/spots/s10/merge", json={"targetId": "s6"}, headers=headers("lea")).status_code == 409
    assert client.post("/admin/spots/s7/merge", json={"targetId": "s10"}, headers=headers("lea")).status_code == 409
    assert client.put("/spots/s10/rating", json={"value": 3}, headers=headers("tom")).status_code == 409
    # POST-02 : un post publié hors-ligne sur le spot fusionné va sur le spot conservé
    tom = headers("tom")
    response = client.post("/posts", json={"spotId": "s10", "media": [upload(client, tom)]}, headers=tom)
    assert response.status_code == 201 and response.json()["spotId"] == "s6"
