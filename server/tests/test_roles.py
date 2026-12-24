"""ROLE-04 à ROLE-10, MOD-14 : rôles, suspension et réactivation."""
from tests.conftest import headers, new_member


def test_mod_14_suspendre_puis_reactiver(client, db):
    uid, auth = new_member(client, "Futur Suspendu")
    assert client.post("/posts/p5/comments", json={"text": "avant"}, headers=auth).status_code == 201

    refused = client.post(f"/admin/users/{uid}/suspend", json={"reason": "x"}, headers=headers("tom"))
    assert refused.status_code == 403 and refused.json()["code"] == "forbidden_role"
    response = client.post(f"/admin/users/{uid}/suspend", json={"reason": "Spam répété"}, headers=headers("lea"))
    assert response.status_code == 200
    profile = db.document(f"users/{uid}").get().to_dict()
    assert profile["status"] == "suspended" and profile["suspendedReason"] == "Spam répété"

    blocked = client.post("/posts/p5/comments", json={"text": "après"}, headers=auth)
    assert blocked.status_code == 403 and blocked.json()["code"] == "suspended"
    assert client.put("/posts/p5/like", headers=auth).json()["code"] == "suspended"

    assert client.post(f"/admin/users/{uid}/reactivate", headers=headers("lea")).status_code == 200
    assert client.post("/posts/p5/comments", json={"text": "de retour"}, headers=auth).status_code == 201
    assert len(list(db.collection("auditLog").where("targetId", "==", uid).stream())) == 2


def test_mod_14_limites(client):
    assert client.post("/admin/users/lea/suspend", json={}, headers=headers("lea")).status_code == 422  # soi-même
    refused = client.post("/admin/users/me/suspend", json={}, headers=headers("lea"))  # un modérateur ne suspend pas un admin
    assert refused.status_code == 403 and refused.json()["code"] == "forbidden_role"
    assert client.post("/admin/users/inconnu/suspend", json={}, headers=headers("lea")).status_code == 404


def test_role_04_seul_un_admin_change_un_role(client, db):
    uid, _ = new_member(client, "Futur Modo")
    refused = client.put(f"/admin/users/{uid}/role", json={"role": "moderator"}, headers=headers("lea"))
    assert refused.status_code == 403 and refused.json()["code"] == "forbidden_role"
    assert client.put(f"/admin/users/{uid}/role", json={"role": "boss"}, headers=headers("me")).status_code == 422
    response = client.put(f"/admin/users/{uid}/role", json={"role": "moderator"}, headers=headers("me"))
    assert response.status_code == 200 and db.document(f"users/{uid}").get().get("role") == "moderator"
    # Le nouveau rôle est pris en compte tout de suite (lu dans le profil, pas dans le jeton)
    assert client.put("/admin/users/me/role", json={"role": "user"}, headers=headers("me")).status_code == 409  # dernier admin
