"""MOD-08 à MOD-13 : signalements et masquage automatique (vecteur §5.4.4 sur p14)."""
from tests.conftest import headers


def report(client, uid, target_id="p14", target_type="post", **extra):
    return client.post("/reports", json={"targetType": target_type, "targetId": target_id, "reason": "spam", **extra},
                       headers=headers(uid))


def test_mod_10_masquage_automatique_a_3_signaleurs(client, db):
    def s12():
        spot = db.document("spots/s12").get().to_dict()
        return spot["postCount"], spot["coverUrl"]

    first = report(client, "tom")
    assert first.status_code == 201 and first.json() == {"id": "post_p14_tom", "autoHidden": False}
    assert report(client, "tom").status_code == 200  # même personne : compté une fois
    assert report(client, "nina").json()["autoHidden"] is False
    assert s12()[0] == 1

    third = report(client, "yanis")
    assert third.json()["autoHidden"] is True
    post = db.document("posts/p14").get().to_dict()
    assert post["hidden"] is True and post["hiddenBy"] == "auto"
    assert s12() == (0, None)
    audit = list(db.collection("auditLog").where("action", "==", "auto_hide_post").where("targetId", "==", "p14").stream())
    assert len(audit) == 1 and audit[0].get("actorId") == "system"

    # Réafficher : les signalements ouverts sont classés, seuls les nouveaux comptent
    assert client.post("/admin/posts/p14/unhide", headers=headers("lea")).status_code == 200
    assert db.document("reports/post_p14_tom").get().get("status") == "dismissed"
    assert s12()[0] == 1 and s12()[1].endswith("/market1/1080/1350")
    again = report(client, "me")
    assert again.status_code == 201 and again.json()["autoHidden"] is False
    assert db.document("posts/p14").get().get("hidden") is False


def test_mod_08_validation(client):
    assert report(client, "sarah").status_code == 422  # son propre post
    assert report(client, "tom", target_id="inconnu").status_code == 404
    assert report(client, "tom", reason="bof").status_code == 422
    assert report(client, "tom", target_id="c8", target_type="comment").status_code == 422  # postId manquant
    assert report(client, "nina", target_id="c8", target_type="comment", postId="p3").status_code == 201
    assert report(client, "tom", target_id="me", target_type="user").status_code == 201
    assert report(client, "tom", target_id="tom", target_type="user").status_code == 422
    suspended = report(client, "spam", target_id="s1", target_type="spot")
    assert suspended.status_code == 403 and suspended.json()["code"] == "suspended"


def test_mod_10_post_deja_masque_et_classer(client, db):
    # p17 est déjà masqué (r1, r2 ouverts) : un 3e signaleur ne change rien au masquage
    assert report(client, "nina", target_id="p17").json()["autoHidden"] is False
    response = client.post("/admin/reports/dismiss", json={"targetType": "post", "targetId": "p17"},
                           headers=headers("lea"))
    assert response.status_code == 200 and response.json() == {"dismissed": 3}
    assert db.document("reports/post_p17_sarah").get().get("status") == "dismissed"
    resolved = db.collection("users/sarah/notifications").where("type", "==", "report_resolved").stream()
    assert len(list(resolved)) == 1  # chaque signaleur est prévenu, sans le détail de l'action
    assert client.post("/admin/reports/dismiss", json={"targetType": "post", "targetId": "p17"},
                       headers=headers("tom")).status_code == 403


def test_mod_18_reglage_du_seuil(client, db):
    refused = client.put("/admin/settings/moderation", json={"autoHideThreshold": 5}, headers=headers("lea"))
    assert refused.status_code == 403 and refused.json()["code"] == "forbidden_role"
    assert client.put("/admin/settings/moderation", json={"autoHideThreshold": 21}, headers=headers("me")).status_code == 422
    assert client.put("/admin/settings/moderation", json={"autoHideThreshold": 5}, headers=headers("me")).status_code == 200
    assert db.document("settings/moderation").get().get("autoHideThreshold") == 5
    client.put("/admin/settings/moderation", json={"autoHideThreshold": 3}, headers=headers("me"))
