"""MSG-01 à MSG-09 et décision 25 : messagerie."""
from tests.conftest import headers


def test_msg_01_conversation_a_deux(client, db):
    response = client.post("/conversations", json={"participantIds": ["tom"]}, headers=headers("me"))
    assert response.status_code == 201 and response.json() == {"id": "dm_me_tom"}
    assert client.post("/conversations", json={"participantIds": ["me"]}, headers=headers("tom")).status_code == 200
    seeded = client.post("/conversations", json={"participantIds": ["lea"]}, headers=headers("me"))
    assert seeded.status_code == 200 and seeded.json() == {"id": "dm_lea_me"}
    assert client.post("/conversations", json={"participantIds": ["me"]}, headers=headers("me")).status_code == 422
    assert client.post("/conversations", json={"participantIds": ["inconnu"]}, headers=headers("me")).status_code == 404
    conversation = db.document("conversations/dm_me_tom").get().to_dict()
    assert conversation["participants"] == ["me", "tom"] and conversation["isGroup"] is False


def test_msg_03_messages_et_lecture(client, db):
    me = headers("me")
    assert client.post("/conversations/dm_lea_me/messages", json={"text": " Salut ! "}, headers=me).status_code == 201
    conversation = db.document("conversations/dm_lea_me").get().to_dict()
    assert conversation["lastMessage"]["preview"] == "Salut !" and conversation["lastMessage"]["from"] == "me"

    assert client.post("/conversations/dm_lea_me/messages", json={"spotId": "s1"}, headers=me).status_code == 201
    assert db.document("conversations/dm_lea_me").get().get("lastMessage")["preview"] == "Spot partagé"
    assert client.post("/conversations/dm_lea_me/messages", json={"postId": "p17"}, headers=me).status_code == 404
    assert client.post("/conversations/dm_lea_me/messages", json={}, headers=me).status_code == 422
    assert client.post("/conversations/dm_lea_me/messages", json={"text": "a", "spotId": "s1"}, headers=me).status_code == 422
    assert client.post("/conversations/dm_lea_me/messages", json={"text": "x" * 1001}, headers=me).status_code == 422

    outsider = client.post("/conversations/dm_lea_me/messages", json={"text": "coucou"}, headers=headers("tom"))
    assert outsider.status_code == 403 and outsider.json()["code"] == "not_participant"

    before = db.document("conversations/dm_lea_me").get().get("lastReadAt")["lea"]
    assert client.post("/conversations/dm_lea_me/read", headers=headers("lea")).status_code == 204
    assert db.document("conversations/dm_lea_me").get().get("lastReadAt")["lea"] > before


def test_msg_02_groupes(client, db):
    me = headers("me")
    no_name = client.post("/conversations", json={"participantIds": ["tom", "nina"]}, headers=me)
    assert no_name.status_code == 422
    response = client.post("/conversations", json={"participantIds": ["tom", "nina"], "name": " Apéro "}, headers=me)
    assert response.status_code == 201
    group_id = response.json()["id"]
    group = db.document(f"conversations/{group_id}").get().to_dict()
    assert group["isGroup"] is True and group["name"] == "Apéro" and set(group["participants"]) == {"me", "tom", "nina"}

    assert client.post("/conversations/dm_lea_me/leave", headers=me).status_code == 422  # pas un groupe
    assert client.post(f"/conversations/{group_id}/leave", headers=headers("tom")).status_code == 204
    assert db.document(f"conversations/{group_id}").get().get("participants") == ["me", "nina"]
    left = client.post(f"/conversations/{group_id}/messages", json={"text": "re"}, headers=headers("tom"))
    assert left.status_code == 403

    suspended = client.post("/conversations", json={"participantIds": ["me"]}, headers=headers("spam"))
    assert suspended.status_code == 403 and suspended.json()["code"] == "suspended"
