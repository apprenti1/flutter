"""PROF-14, PROF-17, décision 24 : création du profil et pseudo unique."""
from tests.conftest import headers, new_account


def test_prof_14_profil_cree_avec_pseudo_unique(client, db):
    uid1, auth1 = new_account("Léa Martin")
    response = client.post("/me/profile", json={"displayName": "Léa Martin"}, headers=auth1)
    assert response.status_code == 201
    assert response.json() == {"uid": uid1, "handle": "lea.martin"}

    profile = db.document(f"users/{uid1}").get().to_dict()
    assert profile["role"] == "user" and profile["status"] == "active"
    assert profile["postCount"] == profile["followerCount"] == 0
    assert db.document("handles/lea.martin").get().get("uid") == uid1

    # Même nom : le pseudo suivant est libre
    uid2, auth2 = new_account("Léa Martin")
    assert client.post("/me/profile", json={"displayName": "Léa Martin"}, headers=auth2).json()["handle"] == "lea.martin2"

    # Idempotent : 200 avec les valeurs existantes
    again = client.post("/me/profile", json={"displayName": "Autre"}, headers=auth1)
    assert again.status_code == 200 and again.json()["handle"] == "lea.martin"


def test_prof_14_changer_de_pseudo(client, db):
    uid, auth = new_account("Bob")
    client.post("/me/profile", json={"displayName": "Bob"}, headers=auth)
    old = db.document(f"users/{uid}").get().get("handle")

    assert client.put("/me/handle", json={"handle": "Lea.Explore"}, headers=auth).status_code == 409  # pris par lea
    assert client.put("/me/handle", json={"handle": "ab"}, headers=auth).status_code == 422
    response = client.put("/me/handle", json={"handle": "  Bob.Nouveau "}, headers=auth)
    assert response.status_code == 200 and response.json() == {"handle": "bob.nouveau"}
    assert not db.document(f"handles/{old}").get().exists  # l'ancien est libéré
    assert db.document(f"users/{uid}").get().get("handle") == "bob.nouveau"


def test_api_10_sans_jeton_401(client):
    assert client.post("/posts", json={}).status_code == 401
    assert client.post("/posts", json={}, headers={"Authorization": "Bearer faux"}).status_code == 401


def test_spot_20_creation_v2_refuse_photo_urls(client, db):
    body = {"title": "Spot test", "category": "cafe", "location": {"lat": 48.85, "lng": 2.35}}
    assert client.post("/spots", json={**body, "photoUrls": []}, headers=headers("tom")).status_code == 422
    response = client.post("/spots", json={**body, "id": "6F9619FF-8B86-D011-B42D-00CF4FC964FF"}, headers=headers("tom"))
    assert response.status_code == 201 and response.json()["id"] == "6f9619ff-8b86-d011-b42d-00cf4fc964ff"
    spot = db.document("spots/6f9619ff-8b86-d011-b42d-00cf4fc964ff").get().to_dict()
    assert spot["status"] == "active" and spot["postCount"] == 0 and spot["coverUrl"] is None
    assert spot["ratingHistogram"] == {"1": 0, "2": 0, "3": 0, "4": 0, "5": 0}
    again = client.post("/spots", json={**body, "id": "6f9619ff-8b86-d011-b42d-00cf4fc964ff"}, headers=headers("tom"))
    assert again.status_code == 200
