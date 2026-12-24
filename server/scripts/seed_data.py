"""Données de démonstration : portage Python de maquettes/assets/data.js.

Mêmes identifiants que les maquettes (uids me, lea…, spots s1…s12, posts p1…p17,
commentaires c1…c18) pour pouvoir comparer l'app aux maquettes.
Les dates sont celles de data.js : seed.py les décale pour que la plus récente
soit « maintenant » (l'app a l'air fraîche à chaque lancement).

Écarts volontaires avec data.js (expliqués dans server/README.md) :
- les conversations à deux ont l'id dm_<uidMin>_<uidMax> (MSG-01) au lieu de m1, m2, m4 ;
- les signalements ont l'id <targetType>_<targetId>_<reporterId> (MOD-09) ;
- les notifications like et follow ont un id déterministe (NOTIF-05).
"""

# Mot de passe de tous les comptes de test (émulateur Auth). E-mail : <uid>@spotshare.test
TEST_PASSWORD = "spotshare-demo"
EMAIL_DOMAIN = "spotshare.test"


def photo(seed: str, w: int = 1080, h: int = 1350) -> str:
    return f"https://picsum.photos/seed/{seed}/{w}/{h}"


def avatar(n: int) -> str:
    return f"https://i.pravatar.cc/150?img={n}"


def img(seed: str) -> dict:
    return {"type": "image", "url": photo(seed), "width": 1080, "height": 1350}


def video(url: str, poster_seed: str, duration: float) -> dict:
    return {"type": "video", "url": url, "posterUrl": photo(poster_seed), "durationSec": duration}


V = {
    "flower": "https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4",
    "friday": "https://interactive-examples.mdn.mozilla.net/media/cc0-videos/friday.mp4",
    "s5": "https://samplelib.com/lib/preview/mp4/sample-5s.mp4",
    "s10": "https://samplelib.com/lib/preview/mp4/sample-10s.mp4",
    "s15": "https://samplelib.com/lib/preview/mp4/sample-15s.mp4",
    "s20": "https://samplelib.com/lib/preview/mp4/sample-20s.mp4",
}

# role : user | moderator | admin — status : active | suspended
USERS = [
    {"uid": "me", "displayName": "Elias", "handle": "elias", "avatarUrl": avatar(12), "bio": "Chasseur de cafés et de rooftops ☕🌆", "role": "admin", "status": "active", "createdAt": "2026-09-01T10:00:00Z"},
    {"uid": "lea", "displayName": "Léa Martin", "handle": "lea.explore", "avatarUrl": avatar(47), "bio": "Street art & balades", "role": "moderator", "status": "active", "createdAt": "2026-09-12T10:00:00Z"},
    {"uid": "yanis", "displayName": "Yanis B.", "handle": "yanis.spots", "avatarUrl": avatar(33), "bio": "Paris by night", "role": "user", "status": "active", "createdAt": "2026-10-02T10:00:00Z"},
    {"uid": "sarah", "displayName": "Sarah K.", "handle": "sarahk", "avatarUrl": avatar(45), "bio": "Foodie", "role": "user", "status": "active", "createdAt": "2026-10-15T10:00:00Z"},
    {"uid": "tom", "displayName": "Tom Leroy", "handle": "tom.leroy", "avatarUrl": avatar(68), "bio": "Parcs & vélo", "role": "user", "status": "active", "createdAt": "2026-10-20T10:00:00Z"},
    {"uid": "nina", "displayName": "Nina", "handle": "nina.nomad", "avatarUrl": avatar(25), "bio": "Toujours en vadrouille", "role": "user", "status": "active", "createdAt": "2026-11-03T10:00:00Z"},
    {"uid": "spam", "displayName": "PromoDeals", "handle": "promo.deals", "avatarUrl": avatar(60), "bio": "Les meilleures promos !!!", "role": "user", "status": "suspended", "createdAt": "2026-12-01T10:00:00Z",
     "suspendedAt": "2026-12-02T10:05:00Z", "suspendedReason": "Compte qui poste des promos"},
]

# createdBy de data.js devient authorId ; ratingSum / ratingCount sont les compteurs de la maquette
SPOTS = [
    {"id": "s1", "title": "Rooftop du Perchoir", "category": "viewpoint", "address": "14 Rue Crespin du Gast, 75011 Paris", "location": {"lat": 48.8656, "lng": 2.3803}, "tags": ["rooftop", "sunset", "cocktails"], "description": "Vue à 360° sur les toits de Paris. Idéal au coucher du soleil.", "authorId": "lea", "ratingSum": 602, "ratingCount": 128, "createdAt": "2026-10-09T18:20:00Z"},
    {"id": "s2", "title": "Café Loustic", "category": "cafe", "address": "40 Rue Chapon, 75003 Paris", "location": {"lat": 48.8640, "lng": 2.3570}, "tags": ["specialty", "work-friendly"], "description": "Café de spécialité, latte art impeccable et cookies maison.", "authorId": "sarah", "ratingSum": 288, "ratingCount": 64, "createdAt": "2026-10-19T09:05:00Z"},
    {"id": "s3", "title": "Rue Dénoyez", "category": "street_art", "address": "Rue Dénoyez, 75020 Paris", "location": {"lat": 48.8722, "lng": 2.3770}, "tags": ["graffiti", "belleville"], "description": "La rue la plus colorée de Belleville, les fresques changent chaque semaine.", "authorId": "yanis", "ratingSum": 1013, "ratingCount": 211, "createdAt": "2026-10-08T15:40:00Z"},
    {"id": "s4", "title": "Parc des Buttes-Chaumont", "category": "park", "address": "1 Rue Botzaris, 75019 Paris", "location": {"lat": 48.8809, "lng": 2.3828}, "tags": ["nature", "picnic", "running"], "description": "Temple de la Sibylle, cascades et pelouses en pente.", "authorId": "tom", "ratingSum": 1970, "ratingCount": 402, "createdAt": "2026-10-07T11:00:00Z"},
    {"id": "s5", "title": "Le Train Bleu", "category": "restaurant", "address": "Place Louis-Armand, 75012 Paris", "location": {"lat": 48.8443, "lng": 2.3740}, "tags": ["historic", "brunch"], "description": "Restaurant Belle Époque dans la gare de Lyon.", "authorId": "nina", "ratingSum": 427, "ratingCount": 97, "createdAt": "2026-10-06T20:15:00Z"},
    {"id": "s6", "title": "Canal Saint-Martin", "category": "viewpoint", "address": "Quai de Valmy, 75010 Paris", "location": {"lat": 48.8710, "lng": 2.3650}, "tags": ["canal", "apero"], "description": "Passerelles en fer, péniches et écluses.", "authorId": "me", "ratingSum": 727, "ratingCount": 158, "createdAt": "2026-10-05T17:30:00Z"},
    {"id": "s7", "title": "Ten Belles", "category": "cafe", "address": "10 Rue de la Grange aux Belles, 75010 Paris", "location": {"lat": 48.8722, "lng": 2.3654}, "tags": ["specialty", "pastry"], "description": "Torréfaction maison et pâtisseries.", "authorId": "me", "ratingSum": 176, "ratingCount": 41, "createdAt": "2026-10-03T08:45:00Z"},
    {"id": "s8", "title": "Sacré-Cœur, marches ouest", "category": "viewpoint", "address": "35 Rue du Chevalier de la Barre, 75018 Paris", "location": {"lat": 48.8867, "lng": 2.3431}, "tags": ["montmartre", "sunset"], "description": "Moins de monde que le parvis, même vue.", "authorId": "lea", "ratingSum": 1504, "ratingCount": 320, "createdAt": "2026-10-02T19:10:00Z"},
    {"id": "s9", "title": "Jardin du Luxembourg", "category": "park", "address": "75006 Paris", "location": {"lat": 48.8462, "lng": 2.3372}, "tags": ["garden", "classic"], "description": "Chaises vertes, bassin et voiliers.", "authorId": "tom", "ratingSum": 2458, "ratingCount": 512, "createdAt": "2026-09-30T13:00:00Z"},
    {"id": "s10", "title": "Place de la République", "category": "street_art", "address": "Place de la République, 75003 Paris", "location": {"lat": 48.8676, "lng": 2.3631}, "tags": ["invader", "skate"], "description": "Mosaïques Invader, skateurs et manifs.", "authorId": "yanis", "ratingSum": 244, "ratingCount": 58, "createdAt": "2026-09-28T10:20:00Z"},
    {"id": "s11", "title": "Pont Alexandre III", "category": "viewpoint", "address": "Pont Alexandre III, 75008 Paris", "location": {"lat": 48.8639, "lng": 2.3136}, "tags": ["seine", "golden-hour"], "description": "Le pont le plus doré de Paris, vue sur la tour Eiffel.", "authorId": "nina", "ratingSum": 870, "ratingCount": 180, "createdAt": "2026-11-10T16:00:00Z"},
    {"id": "s12", "title": "Marché des Enfants Rouges", "category": "restaurant", "address": "39 Rue de Bretagne, 75003 Paris", "location": {"lat": 48.8627, "lng": 2.3619}, "tags": ["market", "street-food"], "description": "Le plus vieux marché couvert de Paris, cuisines du monde.", "authorId": "sarah", "ratingSum": 690, "ratingCount": 150, "createdAt": "2026-11-12T12:00:00Z"},
]

# likeCount : compteurs de la maquette (gardés tels quels, voir LIKES)
POSTS = [
    {"id": "p1", "spotId": "s1", "authorId": "lea", "media": [img("roof1"), video(V["flower"], "roof2", 5), img("roof3")], "caption": "Coucher de soleil incroyable ce soir 🌅", "likeCount": 842, "createdAt": "2026-12-09T18:20:00Z"},
    {"id": "p2", "spotId": "s2", "authorId": "sarah", "media": [img("coffee1"), img("coffee2")], "caption": "Le meilleur flat white du Marais ☕", "likeCount": 391, "createdAt": "2026-12-09T09:05:00Z"},
    {"id": "p3", "spotId": "s3", "authorId": "yanis", "media": [video(V["s10"], "graff1", 10)], "caption": "Nouvelle fresque en cours, ça bombe 🎨", "likeCount": 1520, "createdAt": "2026-12-08T15:40:00Z"},
    {"id": "p4", "spotId": "s4", "authorId": "tom", "media": [img("park1"), img("park2")], "caption": "Pique-nique au temple de la Sibylle", "likeCount": 2304, "createdAt": "2026-12-07T11:00:00Z"},
    {"id": "p5", "spotId": "s5", "authorId": "nina", "media": [img("resto1"), img("resto2"), img("resto3")], "caption": "Ce plafond… brunch du dimanche ✨", "likeCount": 655, "createdAt": "2026-12-06T20:15:00Z"},
    {"id": "p6", "spotId": "s6", "authorId": "me", "media": [video(V["friday"], "canal1", 8), img("canal2")], "caption": "Apéro au bord du canal 🍹", "likeCount": 980, "createdAt": "2026-12-05T17:30:00Z"},
    {"id": "p7", "spotId": "s7", "authorId": "me", "media": [img("coffee3")], "caption": "Croissant + filtre, combo parfait", "likeCount": 214, "createdAt": "2026-12-03T08:45:00Z"},
    {"id": "p8", "spotId": "s8", "authorId": "lea", "media": [video(V["s15"], "sacre1", 15)], "caption": "Musiciens au coucher du soleil 🎸", "likeCount": 1890, "createdAt": "2026-12-02T19:10:00Z"},
    {"id": "p9", "spotId": "s9", "authorId": "tom", "media": [img("lux1"), img("lux2")], "caption": "Les voiliers du bassin ⛵", "likeCount": 2750, "createdAt": "2026-11-30T13:00:00Z"},
    {"id": "p10", "spotId": "s10", "authorId": "yanis", "media": [img("invader1"), img("invader2")], "caption": "12 Invaders trouvés en 1 km 👾", "likeCount": 430, "createdAt": "2026-11-28T10:20:00Z"},
    {"id": "p11", "spotId": "s3", "authorId": "lea", "media": [img("graff2"), img("graff3")], "caption": "Belleville a encore changé de couleurs", "likeCount": 702, "createdAt": "2026-12-10T08:15:00Z"},
    {"id": "p12", "spotId": "s1", "authorId": "sarah", "media": [video(V["s5"], "roof4", 5)], "caption": "Timelapse du rooftop", "likeCount": 512, "createdAt": "2026-12-10T07:40:00Z"},
    {"id": "p13", "spotId": "s11", "authorId": "nina", "media": [video(V["s20"], "bridge1", 20), img("bridge2")], "caption": "Golden hour sur la Seine", "likeCount": 1340, "createdAt": "2026-12-10T06:30:00Z"},
    {"id": "p14", "spotId": "s12", "authorId": "sarah", "media": [img("market1"), img("market2"), img("market3")], "caption": "Tour du monde en 3 stands 🌮🍜🥙", "likeCount": 610, "createdAt": "2026-12-09T13:10:00Z"},
    {"id": "p15", "spotId": "s4", "authorId": "yanis", "media": [video(V["s10"], "park3", 10)], "caption": "Footing du matin 🏃", "likeCount": 288, "createdAt": "2026-12-08T07:00:00Z"},
    {"id": "p16", "spotId": "s6", "authorId": "tom", "media": [img("canal3")], "caption": "Écluse ouverte, péniche qui passe", "likeCount": 199, "createdAt": "2026-12-04T15:00:00Z"},
    {"id": "p17", "spotId": "s2", "authorId": "spam", "media": [img("promo1")], "caption": "-90% CLIQUEZ ICI !!! lien en bio", "likeCount": 2, "createdAt": "2026-12-10T09:00:00Z",
     "hidden": True, "hiddenBy": "me", "hiddenAt": "2026-12-10T09:50:00Z"},
]

# Commentaires par post (commentCount est recalculé à partir de cette liste)
COMMENTS = {
    "p1": [{"id": "c1", "authorId": "yanis", "text": "Le meilleur coucher de soleil de Paris 🔥", "createdAt": "2026-12-09T19:00:00Z"},
           {"id": "c2", "authorId": "sarah", "text": "Les cocktails sont chers mais la vue vaut le coup", "createdAt": "2026-12-09T20:12:00Z"},
           {"id": "c3", "authorId": "me", "text": "On y va samedi !", "createdAt": "2026-12-10T08:30:00Z"}],
    "p2": [{"id": "c4", "authorId": "lea", "text": "Leur flat white ☕😍", "createdAt": "2026-12-09T10:00:00Z"},
           {"id": "c5", "authorId": "tom", "text": "Prises dispo partout, top pour bosser", "createdAt": "2026-12-09T11:30:00Z"}],
    "p3": [{"id": "c6", "authorId": "nina", "text": "Ça change tout le temps, j'adore", "createdAt": "2026-12-08T16:00:00Z"},
           {"id": "c7", "authorId": "me", "text": "Spot validé 👌", "createdAt": "2026-12-08T17:20:00Z"},
           {"id": "c8", "authorId": "tom", "text": "Allez-y le dimanche matin, personne", "createdAt": "2026-12-08T18:00:00Z"},
           {"id": "c9", "authorId": "lea", "text": "Nouvelle fresque depuis hier !", "createdAt": "2026-12-09T09:00:00Z"}],
    "p4": [{"id": "c10", "authorId": "sarah", "text": "Pique-nique parfait", "createdAt": "2026-12-07T13:00:00Z"},
           {"id": "c11", "authorId": "yanis", "text": "Le temple au lever du soleil 😮", "createdAt": "2026-12-07T14:00:00Z"}],
    "p5": [{"id": "c12", "authorId": "lea", "text": "Ce plafond !!", "createdAt": "2026-12-06T21:00:00Z"}],
    "p6": [{"id": "c13", "authorId": "tom", "text": "Mon coin préféré", "createdAt": "2026-12-05T18:00:00Z"},
           {"id": "c14", "authorId": "nina", "text": "Ambiance au top l'été", "createdAt": "2026-12-05T19:00:00Z"}],
    "p8": [{"id": "c15", "authorId": "sarah", "text": "Les musiciens le soir ❤️", "createdAt": "2026-12-02T20:00:00Z"}],
    "p11": [{"id": "c16", "authorId": "me", "text": "Faut que j'y retourne", "createdAt": "2026-12-10T09:00:00Z"}],
    "p13": [{"id": "c17", "authorId": "lea", "text": "Magnifique 😍", "createdAt": "2026-12-10T07:00:00Z"}],
    "p14": [{"id": "c18", "authorId": "tom", "text": "Le stand marocain 🤤", "createdAt": "2026-12-09T14:00:00Z"}],
}

# J'aime connus : MY_LIKES de data.js + ceux des notifications n1 et n7.
# likeCount garde les valeurs de la maquette (les autres J'aime sont « anonymes »).
LIKES = [("me", "p3"), ("me", "p4"), ("me", "p13"), ("lea", "p6"), ("yanis", "p7")]

FAVORITES = {"me": ["s3", "s4", "s11"]}  # MY_FAVORITES

# Notes connues : MY_RATINGS + celle de la notification n5. Les autres sont dans
# les compteurs ratingCount / ratingSum (répartition calculée par seed.py).
RATINGS = [("me", "s3", 5), ("me", "s4", 5), ("me", "s1", 4), ("tom", "s6", 5)]

# FOLLOWING de me + sarah -> me (notification n3) + quelques abonnés de plus
FOLLOWS = [("me", "lea"), ("me", "yanis"), ("me", "nina"), ("sarah", "me"), ("lea", "me"), ("yanis", "me"),
           ("tom", "lea"), ("nina", "lea")]

CONVERSATIONS = [
    {"id": "dm_lea_me", "mockId": "m1", "participants": ["lea", "me"], "createdBy": "lea",
     "lastReadAt": {"me": "2026-12-10T09:00:00Z", "lea": "2026-12-10T09:10:00Z"}},
    {"id": "dm_me_yanis", "mockId": "m2", "participants": ["me", "yanis"], "createdBy": "me",
     "lastReadAt": {"me": "2026-12-09T20:00:00Z", "yanis": "2026-12-10T08:00:00Z"}},
    {"id": "m3", "mockId": "m3", "participants": ["me", "sarah", "tom"], "name": "Brunch du dimanche 🥐", "createdBy": "sarah",
     "lastReadAt": {"me": "2026-12-08T12:00:00Z"}},
    {"id": "dm_me_nina", "mockId": "m4", "participants": ["me", "nina"], "createdBy": "nina",
     "lastReadAt": {"me": "2026-12-01T12:00:00Z", "nina": "2026-12-01T12:00:00Z"}},
]

MESSAGES = {
    "dm_lea_me": [{"id": "x1", "from": "lea", "text": "Tu as vu le nouveau rooftop ?", "createdAt": "2026-12-10T08:50:00Z"},
                  {"id": "x2", "from": "lea", "postId": "p1", "createdAt": "2026-12-10T08:51:00Z"},
                  {"id": "x3", "from": "me", "text": "Trop beau ! On y va samedi ?", "createdAt": "2026-12-10T09:00:00Z"},
                  {"id": "x4", "from": "lea", "text": "Carrément, 18h là-bas 🌅", "createdAt": "2026-12-10T09:10:00Z"}],
    "dm_me_yanis": [{"id": "x5", "from": "me", "spotId": "s3", "createdAt": "2026-12-09T19:55:00Z"},
                    {"id": "x6", "from": "yanis", "text": "Je connais, j'y étais hier pour filmer 🎥", "createdAt": "2026-12-09T20:10:00Z"},
                    {"id": "x7", "from": "yanis", "text": "Je poste la vidéo demain", "createdAt": "2026-12-10T08:00:00Z"}],
    "m3": [{"id": "x8", "from": "sarah", "text": "Dimanche brunch au Train Bleu ?", "createdAt": "2026-12-08T11:00:00Z"},
           {"id": "x9", "from": "tom", "text": "Partant !", "createdAt": "2026-12-08T11:30:00Z"},
           {"id": "x10", "from": "sarah", "spotId": "s5", "createdAt": "2026-12-08T11:31:00Z"},
           {"id": "x11", "from": "sarah", "text": "J'ai réservé pour 4 à 11h30", "createdAt": "2026-12-10T10:00:00Z"}],
    "dm_me_nina": [{"id": "x12", "from": "nina", "text": "Merci pour le conseil du Luxembourg !", "createdAt": "2026-12-01T11:00:00Z"},
                   {"id": "x13", "from": "me", "text": "Avec plaisir 😊", "createdAt": "2026-12-01T12:00:00Z"}],
}

# Notifications de me (n1 et n3 ont l'id déterministe de NOTIF-05)
NOTIFICATIONS = {
    "me": [
        {"id": "like_lea_p6", "mockId": "n1", "type": "like", "actorId": "lea", "postId": "p6", "createdAt": "2026-12-10T10:30:00Z", "read": False},
        {"id": "n2", "type": "comment", "actorId": "nina", "postId": "p6", "text": "Ambiance au top l'été", "createdAt": "2026-12-10T09:40:00Z", "read": False},
        {"id": "follow_sarah", "mockId": "n3", "type": "follow", "actorId": "sarah", "createdAt": "2026-12-10T08:00:00Z", "read": False},
        {"id": "n4", "type": "edit_approved", "actorId": "lea", "spotId": "s2", "createdAt": "2026-12-09T18:00:00Z", "read": True},
        {"id": "n5", "type": "rating", "actorId": "tom", "spotId": "s6", "value": 5, "createdAt": "2026-12-09T12:00:00Z", "read": True},
        {"id": "n6", "type": "mention", "actorId": "yanis", "postId": "p3", "text": "@elias regarde ça", "createdAt": "2026-12-08T16:30:00Z", "read": True},
        {"id": "like_yanis_p7", "mockId": "n7", "type": "like", "actorId": "yanis", "postId": "p7", "createdAt": "2026-12-07T09:00:00Z", "read": True},
        {"id": "n8", "type": "report_resolved", "actorId": None, "spotId": "s2", "createdAt": "2026-12-06T10:00:00Z", "read": True},
    ],
}

EDIT_SUGGESTIONS = [
    {"id": "e1", "spotId": "s2", "authorId": "tom", "changes": {"address": {"from": "40 Rue Chapon, 75003 Paris", "to": "40 Rue Chapon, 75003 Paris (entrée cour)"}}, "reason": "L'entrée est dans la cour", "status": "pending", "createdAt": "2026-12-10T08:00:00Z"},
    {"id": "e2", "spotId": "s3", "authorId": "nina", "changes": {"title": {"from": "Rue Dénoyez", "to": "Rue Dénoyez (street art)"}, "tags": {"from": ["graffiti", "belleville"], "to": ["graffiti", "belleville", "fresque"]}}, "reason": "Plus clair", "status": "pending", "createdAt": "2026-12-09T15:00:00Z"},
    {"id": "e3", "spotId": "s9", "authorId": "sarah", "changes": {"location": {"from": {"lat": 48.8462, "lng": 2.3372}, "to": {"lat": 48.8467, "lng": 2.3370}}}, "reason": "Le pin est décalé", "status": "pending", "createdAt": "2026-12-09T10:00:00Z"},
    {"id": "e4", "spotId": "s2", "authorId": "lea", "changes": {"category": {"from": "restaurant", "to": "cafe"}}, "reason": "C'est un café", "status": "approved", "reviewedBy": "me", "reviewedAt": "2026-12-08T10:30:00Z", "createdAt": "2026-12-08T10:00:00Z"},
    {"id": "e5", "spotId": "s5", "authorId": "spam", "changes": {"title": {"from": "Le Train Bleu", "to": "PROMO -90%"}}, "reason": "", "status": "rejected", "reviewedBy": "lea", "reviewedAt": "2026-12-07T10:10:00Z", "rejectReason": "Publicité", "createdAt": "2026-12-07T10:00:00Z"},
]

REPORTS = [
    {"mockId": "r1", "targetType": "post", "targetId": "p17", "reporterId": "sarah", "reason": "spam", "details": "Pub déguisée", "status": "open", "createdAt": "2026-12-10T09:30:00Z"},
    {"mockId": "r2", "targetType": "post", "targetId": "p17", "reporterId": "tom", "reason": "spam", "details": "", "status": "open", "createdAt": "2026-12-10T09:45:00Z"},
    {"mockId": "r3", "targetType": "spot", "targetId": "s10", "reporterId": "nina", "reason": "duplicate", "details": "Doublon possible avec un autre spot République", "status": "open", "createdAt": "2026-12-09T17:00:00Z"},
    {"mockId": "r4", "targetType": "comment", "targetId": "c8", "postId": "p3", "reporterId": "yanis", "reason": "other", "details": "Hors sujet", "status": "dismissed", "resolvedBy": "lea", "resolvedAt": "2026-12-08T20:00:00Z", "resolution": "dismiss_report", "createdAt": "2026-12-08T19:00:00Z"},
    {"mockId": "r5", "targetType": "user", "targetId": "spam", "reporterId": "lea", "reason": "spam", "details": "Compte qui poste des promos", "status": "resolved", "resolvedBy": "lea", "resolvedAt": "2026-12-02T10:05:00Z", "resolution": "suspend_user", "createdAt": "2026-12-02T10:00:00Z"},
]

AUDIT_LOG = [
    {"id": "a1", "actorId": "lea", "action": "suspend_user", "targetType": "user", "targetId": "spam", "details": {"reason": "Compte qui poste des promos"}, "createdAt": "2026-12-02T10:05:00Z"},
    {"id": "a2", "actorId": "me", "action": "approve_edit", "targetType": "spot", "targetId": "s2", "details": {"suggestionId": "e4"}, "createdAt": "2026-12-08T10:30:00Z"},
    {"id": "a3", "actorId": "lea", "action": "reject_edit", "targetType": "spot", "targetId": "s5", "details": {"suggestionId": "e5", "reason": "Publicité"}, "createdAt": "2026-12-07T10:10:00Z"},
    {"id": "a4", "actorId": "me", "action": "hide_post", "targetType": "post", "targetId": "p17", "details": {"spotId": "s2"}, "createdAt": "2026-12-10T09:50:00Z"},
]

MODERATION_SETTINGS = {"autoHideThreshold": 3}
