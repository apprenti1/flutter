"""MOD-01 à MOD-07 : propositions de modification."""
from tests.conftest import headers


def test_mod_01_creer_une_proposition(client, db):
    body = {"changes": {"title": "Le Perchoir (rooftop)"}, "reason": "Nom plus clair"}
    response = client.post("/spots/s1/suggestions", json=body, headers=headers("nina"))
    assert response.status_code == 201
    suggestion = db.document(f"editSuggestions/{response.json()['id']}").get().to_dict()
    assert suggestion["changes"] == {"title": {"from": "Rooftop du Perchoir", "to": "Le Perchoir (rooftop)"}}
    assert suggestion["status"] == "pending"

    assert client.post("/spots/s1/suggestions", json=body, headers=headers("nina")).status_code == 409  # déjà une en attente
    assert client.post("/spots/s1/suggestions", json=body, headers=headers("lea")).status_code == 400  # créatrice
    same = {"changes": {"title": "Rooftop du Perchoir"}, "reason": "rien"}
    assert client.post("/spots/s1/suggestions", json=same, headers=headers("tom")).status_code == 422
    no_reason = {"changes": {"title": "Autre nom"}, "reason": ""}
    assert client.post("/spots/s1/suggestions", json=no_reason, headers=headers("tom")).status_code == 422
    other_field = {"changes": {"ratingCount": 1}, "reason": "triche"}
    assert client.post("/spots/s1/suggestions", json=other_field, headers=headers("tom")).status_code == 422


def test_mod_04_approuver(client, db):
    assert client.post("/admin/suggestions/e1/approve", headers=headers("tom")).status_code == 403
    response = client.post("/admin/suggestions/e1/approve", headers=headers("lea"))
    assert response.status_code == 200 and response.json()["status"] == "approved"
    assert db.document("spots/s2").get().get("address") == "40 Rue Chapon, 75003 Paris (entrée cour)"
    assert client.post("/admin/suggestions/e1/approve", headers=headers("lea")).status_code == 409
    notifications = db.collection("users/tom/notifications").where("type", "==", "edit_approved").stream()
    assert any(n.get("spotId") == "s2" for n in notifications)
    audit = db.collection("auditLog").where("action", "==", "approve_edit").where("targetId", "==", "s2").stream()
    assert len(list(audit)) >= 1


def test_mod_04_conflit_si_la_fiche_a_change(client, db):
    # e3 propose de déplacer s9 ; un modérateur modifie la position avant
    moved = {"location": {"lat": 48.8463, "lng": 2.3373}}
    assert client.patch("/spots/s9", json=moved, headers=headers("me")).status_code == 200
    response = client.post("/admin/suggestions/e3/approve", headers=headers("lea"))
    assert response.status_code == 409 and "changé" in response.json()["detail"]
    assert db.document("editSuggestions/e3").get().get("status") == "pending"


def test_mod_05_refuser(client, db):
    assert client.post("/admin/suggestions/e2/reject", json={"reason": ""}, headers=headers("lea")).status_code == 422
    response = client.post("/admin/suggestions/e2/reject", json={"reason": "Titre trop long"}, headers=headers("lea"))
    assert response.status_code == 200
    suggestion = db.document("editSuggestions/e2").get().to_dict()
    assert suggestion["status"] == "rejected" and suggestion["rejectReason"] == "Titre trop long"
    assert db.document("spots/s3").get().get("title") == "Rue Dénoyez"  # pas modifié


def test_spot_21_modification_directe(client, db):
    refused = client.patch("/spots/s7", json={"title": "Ten Belles Bread"}, headers=headers("tom"))
    assert refused.status_code == 403 and refused.json()["code"] == "not_owner"
    assert client.patch("/spots/s7", json={"title": "ab"}, headers=headers("me")).status_code == 422
    assert client.patch("/spots/s7", json={"ratingCount": 3}, headers=headers("me")).status_code == 422
    assert client.patch("/spots/s7", json={"tags": [" Coffee ", "coffee"]}, headers=headers("me")).status_code == 200
    assert db.document("spots/s7").get().get("tags") == ["coffee"]
