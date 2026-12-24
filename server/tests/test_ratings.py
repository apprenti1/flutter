"""NOTE-01 à NOTE-13 : notes, moyenne arrondie au demi-supérieur (décision 3) et répartition."""
from tests.conftest import headers


def test_note_vecteurs_moyenne_et_repartition(client, db):
    spot_id = client.post("/spots", json={"title": "Spot à noter", "category": "park",
                                          "location": {"lat": 48.8, "lng": 2.3}}, headers=headers("yanis")).json()["id"]

    def rate(uid, value):
        response = client.put(f"/spots/{spot_id}/rating", json={"value": value}, headers=headers(uid))
        assert response.status_code == 200, response.text
        return response.json()["ratingCount"], response.json()["ratingAverage"]

    assert rate("sarah", 4) == (1, 4.0)
    assert rate("tom", 5) == (2, 4.5)
    assert rate("sarah", 2) == (2, 3.5)
    assert rate("sarah", 2) == (2, 3.5)
    assert rate("nina", 5) == (3, 4.0)
    assert rate("lea", 5) == (4, 4.3)  # 17/4 = 4.25 -> 4.3 (demi-supérieur, comme data.js)
    assert rate("nina", 1) == (4, 3.3)  # 13/4 = 3.25 -> 3.3
    for bad in (0, 6, 3.5, None):
        assert client.put(f"/spots/{spot_id}/rating", json={"value": bad}, headers=headers("me")).status_code == 422

    spot = db.document(f"spots/{spot_id}").get().to_dict()
    assert spot["ratingSum"] == 13 and spot["ratingHistogram"] == {"1": 1, "2": 1, "3": 0, "4": 0, "5": 2}
    ratings = db.collection("users/yanis/notifications").where("type", "==", "rating").where("spotId", "==", spot_id)
    assert len(list(ratings.stream())) == 6  # à chaque première note ou changement de valeur (pas le renvoi de 2)


def test_note_02_spot_inconnu(client):
    assert client.put("/spots/inconnu/rating", json={"value": 3}, headers=headers("tom")).status_code == 404
