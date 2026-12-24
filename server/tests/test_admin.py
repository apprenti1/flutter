"""BO-02 à BO-04, FOLLOW-01 à FOLLOW-03, SPOT-22 : tableau de bord, abonnements, suppression de spot."""
from tests.conftest import headers, upload


def test_bo_02_statistiques(client):
    refused = client.get("/admin/stats", headers=headers("tom"))
    assert refused.status_code == 403 and refused.json()["code"] == "forbidden_role"
    body = client.get("/admin/stats", headers=headers("lea")).json()
    assert set(body) == {"kpis", "activity14d", "topSpots"}
    assert set(body["kpis"]) == {"users", "spots", "posts", "videoPosts", "openReports", "openReportTargets",
                                 "pendingSuggestions"}
    assert len(body["activity14d"]) == 14 and set(body["activity14d"][0]) == {"date", "posts", "users"}
    assert body["kpis"]["users"] >= 7 and body["kpis"]["videoPosts"] >= 7
    top = body["topSpots"]
    assert len(top) == 5 and {"id", "title", "postCount", "ratingAverage", "coverUrl"} <= set(top[0])
    assert [s["postCount"] for s in top] == sorted((s["postCount"] for s in top), reverse=True)


def test_follow_01_abonnement(client, db):
    before = db.document("users/sarah").get().get("followerCount")
    response = client.put("/users/sarah/follow", headers=headers("tom"))
    assert response.status_code == 200 and response.json() == {"following": True, "followerCount": before + 1}
    assert client.put("/users/sarah/follow", headers=headers("tom")).json()["followerCount"] == before + 1
    assert db.document("follows/tom_sarah").get().exists
    assert db.document("users/sarah/notifications/follow_tom").get().get("type") == "follow"
    assert client.delete("/users/sarah/follow", headers=headers("tom")).json() == {"following": False, "followerCount": before}
    assert client.put("/users/tom/follow", headers=headers("tom")).status_code == 422
    assert client.put("/users/inconnu/follow", headers=headers("tom")).status_code == 404


def test_spot_22_suppression(client, db):
    yanis, tom = headers("yanis"), headers("tom")
    spot_id = client.post("/spots", json={"title": "Spot éphémère", "category": "other",
                                          "location": {"lat": 48.9, "lng": 2.4}}, headers=yanis).json()["id"]
    client.post("/posts", json={"spotId": spot_id, "media": [upload(client, tom)]}, headers=tom)
    assert client.delete(f"/spots/{spot_id}", headers=tom).status_code == 403
    conflict = client.delete(f"/spots/{spot_id}", headers=yanis)
    assert conflict.status_code == 409  # contient un post d'un autre utilisateur
    assert client.delete(f"/spots/{spot_id}", headers=headers("lea")).status_code == 204
    assert not db.document(f"spots/{spot_id}").get().exists
    assert list(db.collection("posts").where("spotId", "==", spot_id).stream()) == []
