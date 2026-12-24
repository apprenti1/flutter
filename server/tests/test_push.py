"""Notifications push (push.py) : textes, routes, jetons des appareils, envoi FCM simulé."""
from types import SimpleNamespace

import pytest
from firebase_admin import messaging

import push
from tests.conftest import headers, new_member

TOKEN_A = "tokenA_" + "a" * 40
TOKEN_B = "tokenB_" + "b" * 40


@pytest.fixture
def fcm(monkeypatch):
    """Envoi synchrone et FCM simulé : retourne la liste des messages « envoyés ».
    Le jeton TOKEN_B est refusé par FCM (appli désinstallée)."""
    sent: list[messaging.MulticastMessage] = []

    def fake_send(message):
        sent.append(message)
        responses = [
            SimpleNamespace(success=token != TOKEN_B,
                            exception=messaging.UnregisteredError("gone") if token == TOKEN_B else None)
            for token in message.tokens
        ]
        return SimpleNamespace(responses=responses)

    monkeypatch.setattr(push, "ENABLED", True)
    monkeypatch.setattr(push, "_submit", lambda task, *args: task(*args))
    monkeypatch.setattr(messaging, "send_each_for_multicast", fake_send)
    return sent


# ---------- Fonctions pures ----------

def test_routes_des_notifications():
    assert push.notification_route("follow", "lea", None, None) == "/user/lea"
    assert push.notification_route("like", "lea", "p1", None) == "/post/p1"
    assert push.notification_route("rating", "lea", None, "s1") == "/spot/s1"
    assert push.notification_route("report_resolved", None, None, None) == "/notifications"


def test_textes_fr_et_en():
    assert push.notification_texts("like", "fr", "Léa", "Canal", None, None) == \
        ("SpotShare", "Léa a aimé votre post « Canal ».")
    assert push.notification_texts("rating", "en", "Tom", "Park", None, 4)[1] == "Tom gave your spot \"Park\" 4 ★."
    assert push.notification_texts("comment", "fr", None, None, " Top ! ", None)[1] == \
        "Quelqu'un a commenté votre post : Top !"
    assert push.notification_texts("edit_rejected", "fr", "Léa", "Canal", "Doublon", None)[1].endswith("Motif : Doublon")
    for language in ("fr", "en"):
        for type in ("like", "comment", "follow", "rating", "mention", "edit_approved", "edit_rejected",
                     "report_resolved"):
            title, body = push.notification_texts(type, language, "A", "B", "c", 5)
            assert title and body and "{" not in body


def test_textes_des_messages():
    assert push.message_texts("fr", "Léa", None, {"text": "Salut"}) == ("Léa", "Salut")
    assert push.message_texts("fr", "Léa", "Apéro", {"text": "Salut"}) == ("Apéro", "Léa : Salut")
    assert push.message_texts("en", "Lea", None, {"spotId": "s1"}) == ("Lea", "Shared a spot")
    assert push.message_texts("fr", "Léa", "Apéro", {"postId": "p1"}) == ("Apéro", "Léa : a partagé un post")
    assert push.language_of({"language": "de"}) == "fr" and push.language_of(None) == "fr"


def test_message_fcm_android_et_ios():
    message = push.build_message(["t"], "Léa", "Salut", {"route": "/messages/c1", "postId": None},
                                 push.CHANNEL_MESSAGES, collapse_key="c1")
    assert message.data == {"route": "/messages/c1", "title": "Léa", "body": "Salut"}
    assert message.android.priority == "high" and message.android.collapse_key == "c1"
    assert message.android.notification.channel_id == "messages" and message.android.notification.tag == "c1"
    assert message.apns.payload.aps.thread_id == "c1"


# ---------- Route des appareils ----------

def test_enregistrer_et_retirer_un_appareil(client, db):
    uid, auth = new_member(client, "Appareil")
    assert client.put(f"/me/devices/{TOKEN_A}", json={"platform": "android"}, headers=auth).status_code == 204
    assert client.put(f"/me/devices/{TOKEN_A}", json={"platform": "android"}, headers=auth).status_code == 204
    device = db.document(f"users/{uid}/devices/{TOKEN_A}").get()
    assert device.exists and device.get("platform") == "android"
    assert client.put("/me/devices/court", json={}, headers=auth).status_code == 422
    assert client.put(f"/me/devices/{TOKEN_A}", json={"platform": "nokia"}, headers=auth).status_code == 422
    assert client.put(f"/me/devices/{TOKEN_A}", json={}).status_code == 401
    assert client.delete(f"/me/devices/{TOKEN_A}", headers=auth).status_code == 204
    assert not db.document(f"users/{uid}/devices/{TOKEN_A}").get().exists


# ---------- Envoi de bout en bout (FCM simulé) ----------

def test_push_a_l_abonnement_et_jeton_mort_efface(client, db, fcm):
    uid, auth = new_member(client, "Suivie")
    client.put(f"/me/devices/{TOKEN_A}", json={"platform": "android"}, headers=auth)
    client.put(f"/me/devices/{TOKEN_B}", json={"platform": "ios"}, headers=auth)

    assert client.put(f"/users/{uid}/follow", headers=headers("tom")).status_code == 200
    assert len(fcm) == 1
    message = fcm[0]
    assert set(message.tokens) == {TOKEN_A, TOKEN_B}
    assert message.data["type"] == "follow" and message.data["route"] == "/user/tom"
    assert "Tom" in message.notification.body and message.android.notification.channel_id == "social"
    # FCM a refusé TOKEN_B : il est supprimé, TOKEN_A reste
    assert not db.document(f"users/{uid}/devices/{TOKEN_B}").get().exists
    assert db.document(f"users/{uid}/devices/{TOKEN_A}").get().exists


def test_push_d_un_message_aux_autres_participants(client, db, fcm):
    uid, auth = new_member(client, "Correspondant")
    client.put(f"/me/devices/{TOKEN_A}", json={"platform": "android"}, headers=auth)
    conversation = client.post("/conversations", json={"participantIds": [uid]}, headers=headers("nina")).json()["id"]
    assert client.post(f"/conversations/{conversation}/messages", json={"text": "Coucou"},
                       headers=headers("nina")).status_code == 201
    assert len(fcm) == 1
    message = fcm[0]
    assert message.tokens == [TOKEN_A]
    assert message.data["route"] == f"/messages/{conversation}" and message.data["type"] == "message"
    assert message.notification.body == "Coucou" and message.android.collapse_key == conversation


def test_un_push_en_echec_ne_casse_pas_l_api(client, monkeypatch, fcm):
    uid, auth = new_member(client, "Panne")
    client.put(f"/me/devices/{TOKEN_A}", json={"platform": "android"}, headers=auth)

    def broken(message):
        raise RuntimeError("FCM indisponible")

    monkeypatch.setattr(messaging, "send_each_for_multicast", broken)
    assert client.put(f"/users/{uid}/follow", headers=headers("sarah")).status_code == 200
