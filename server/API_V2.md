# Contrat de l'API SpotShare v2

Référence pour l'app Flutter. Principe : **l'app lit Firestore directement, l'API écrit.**
Documentation interactive : `<API_URL>/docs` (local : `http://127.0.0.1:8000/docs`).

- Base : `https://hainu.fr/spotshare/api` en production, `http://127.0.0.1:8000` en local (`tool/dev.sh`).
- Toutes les routes (sauf `/health` et `/uploads/*`) exigent `Authorization: Bearer <Firebase ID token>`. Jeton absent ou invalide → **401**.
- Corps et réponses en JSON **camelCase**.
- Rôle et statut lus dans `users/{uid}` à chaque requête (décision 23) : un changement est immédiat, sans rafraîchir le jeton.

## Erreurs

Toujours `{"detail": ...}`.

| Statut | Quand | Corps |
|---|---|---|
| 401 | jeton absent, invalide ou expiré | `{"detail": "Jeton invalide ou expiré"}` (ou `"Not authenticated"`) |
| 403 | compte suspendu, rôle insuffisant, pas l'auteur, pas participant | `{"detail": "...", "code": "suspended" \| "forbidden_role" \| "not_owner" \| "not_participant"}` |
| 404 | cible absente (ou post masqué pour un non-modérateur) | `{"detail": "Post introuvable"}` |
| 409 | conflit (déjà traité, fiche modifiée, spot fusionné, pseudo pris…) | `{"detail": "..."}` |
| 400 | proposition alors qu'on peut modifier directement | `{"detail": "Modifiez le spot directement"}` |
| 413 / 415 | fichier trop lourd / format refusé | `{"detail": "..."}` |
| 422 | validation | `detail` = chaîne (règle métier) **ou** liste Pydantic `[{"loc","msg","type",...}]` |

Un utilisateur **suspendu** reçoit `403 code=suspended` sur toute route marquée « actif » ci-dessous (décision 15).
« Mod » = rôle `moderator` ou `admin` ; « Admin » = `admin` seulement.

## Profil

| Méthode et chemin | Qui | Corps | Succès |
|---|---|---|---|
| `POST /me/profile` | connecté | `{displayName (1–50), language?: "fr"\|"en", themeMode?: "system"\|"light"\|"dark"}` | **201** `{uid, handle}` à la création ; **200** `{uid, handle}` si le profil existe déjà (idempotent) |
| `PUT /me/handle` | connecté | `{handle}` (trimé, minuscules, `^[a-z0-9._]{3,30}$`) | 200 `{handle}` ; 409 pris ; 422 invalide ; 404 sans profil |

`POST /me/profile` est à appeler juste après l'inscription (et à chaque connexion sans risque). Il crée `users/{uid}` :
`displayName, bio "", avatarUrl (photo du jeton ou ""), language, themeMode, handle, role "user", status "active", postCount, spotCount, followerCount, followingCount (0), createdAt`
et réserve `handles/{handle}` = `{uid}`. Pseudo généré depuis le nom : « Léa Martin » → `lea.martin`, puis `lea.martin2`…
Si l'app a déjà créé le profil elle-même (champs éditables), l'appel le complète (201).

Les champs éditables (`displayName ≤ 50`, `bio ≤ 300`, `avatarUrl`, `language`, `themeMode`) s'écrivent **directement dans Firestore** par le propriétaire (règles).

## Médias

| Méthode et chemin | Qui | Corps | Succès |
|---|---|---|---|
| `POST /media` | actif | multipart : `file` ; option `durationSec` (champ de formulaire, nombre) | **201** `{url, type: "image"\|"video", durationSec?, posterUrl?, width?, height?}` |
| `POST /photos` | connecté | multipart : `file` (image) | **201** `{url}` (v1, avatars) |

- Formats détectés par les octets : JPEG, PNG, WebP (≤ 5 Mo, sinon 413) ; MP4 (≤ 50 Mo, sinon 413). Autre (GIF, MOV QuickTime, WebM…) → 415.
- Vidéo : durée mesurée par `ffprobe` s'il est installé sur le serveur, sinon **`durationSec` envoyé par l'app** (obligatoire dans ce cas, sinon 422). Durée > 60 s → 422 `"Vidéo trop longue (60 s maximum)"`.
- `posterUrl`, `width`, `height` ne sont renvoyés que si ffmpeg est installé. **Sinon l'app extrait la première image et l'envoie comme une image par `POST /media`** (décision 12), puis met son URL dans `posterUrl`.
- URL : `PUBLIC_URL/uploads/<uid>_<uuid>.<ext>`, servie sans jeton.

## Spots

| Méthode et chemin | Qui | Corps | Succès | Erreurs |
|---|---|---|---|---|
| `POST /spots` | actif | `{id?: uuid, title 3–80, description? ≤2000, category, address? ≤200, location {lat,lng}, tags? ≤10 × ≤30 car.}` | **201** `{id}` / **200** `{id}` si déjà créé | 422 (dont `photoUrls` refusé) |
| `PATCH /spots/{id}` | créateur ou Mod, actif | sous-ensemble de `title, description, category, address, location, tags` | 200 `{id}` | 403 `not_owner`, 404, 409 fusionné, 422 (vide ou autre champ) |
| `DELETE /spots/{id}` | créateur (sans posts d'autrui) ou Mod, actif | — | **204** | 403 `not_owner`, 404, 409 posts d'autrui |
| `PUT /spots/{id}/rating` | actif | `{value: 1..5}` (entier strict) | 200 `{ratingCount, ratingAverage}` | 404, 409 fusionné, 422 |
| `POST /spots/{id}/suggestions` | actif, qui ne peut pas modifier | `{changes: {champ: nouvelleValeur}, reason 1–500}` | **201** `{id}` | 400 peut modifier, 404, 409 fusionné ou déjà une en attente, 422 rien ne change |

- `category` ∈ `cafe, viewpoint, street_art, restaurant, park, other`. Tags trimés, minuscules, dédoublonnés.
- `ratingAverage` arrondie au dixième, **demi-supérieur** (décision 3) : 17/4 → 4.3.
- Document `spots/{id}` : champs ci-dessus + `authorId, authorName, ratingCount, ratingSum, ratingAverage, ratingHistogram {"1".."5"}, postCount (posts visibles), coverUrl, coverPostId, status "active"|"merged", mergedInto, createdAt, updatedAt`.
- Suppression : notes, posts (avec J'aime, commentaires, fichiers), favoris de tous les utilisateurs ; propositions en attente refusées (`spot_deleted`).

## Posts

| Méthode et chemin | Qui | Corps | Succès | Erreurs |
|---|---|---|---|---|
| `POST /posts` | actif | `{id?: uuid, spotId, media: Media[1..10], caption? ≤2200}` | **201** `{id, spotId}` / **200** si déjà créé | 403 `not_owner` (média d'un autre), 404 spot, 422 |
| `PATCH /posts/{id}` | auteur, actif | `{caption}` | 200 `{id}` | 403 `not_owner`, 404, 422 |
| `DELETE /posts/{id}` | auteur ou Mod, actif | — | **204** | 403 `not_owner`, 404 |
| `PUT /posts/{id}/like` | actif | — | 200 `{liked: true, likeCount}` (idempotent) | 404 (absent ou masqué) |
| `DELETE /posts/{id}/like` | actif | — | 200 `{liked: false, likeCount}` (idempotent) | 404 |
| `POST /posts/{id}/comments` | actif | `{text 1–500}` | **201** `{id}` | 404, 422 |
| `DELETE /posts/{id}/comments/{cid}` | auteur du commentaire, auteur du post ou Mod, actif | — | **204** | 403 `not_owner`, 404 |

`Media` (tel que renvoyé par `POST /media`) : `{type: "image"|"video", url, posterUrl?, durationSec?, width?, height?}`.
`url` et `posterUrl` doivent venir de `POST /media` **et** appartenir à l'auteur. Une vidéo exige `posterUrl` (image) et `durationSec` (0 < d ≤ 60).

- Spot fusionné : le post est rattaché au spot conservé, la réponse renvoie ce `spotId` (POST-02).
- Document `posts/{id}` : `spotId, authorId, authorName, authorAvatarUrl, media, caption, hashtags (#mot, minuscules), mentions (uid des @pseudo existants), likeCount, commentCount, hidden, hiddenBy, hiddenAt, createdAt`.
- Lecture côté app : toujours `where('hidden', isEqualTo: false)` (ou `where('authorId', isEqualTo: monUid)` pour son profil) sinon les règles refusent la requête.
- Après chaque création, suppression, J'aime, masquage ou fusion, l'API recalcule `postCount` et la couverture du spot (post visible le plus aimé, puis le plus récent ; poster si vidéo) et les compteurs du profil.
- Commentaire : `posts/{id}/comments/{cid}` = `{text, authorId, authorName, authorAvatarUrl, mentions, createdAt}` ; `commentCount` du post mis à jour.
- J'aime : `posts/{id}/likes/{uid}` = `{createdAt}`.

## Signalements

| Méthode et chemin | Qui | Corps | Succès | Erreurs |
|---|---|---|---|---|
| `POST /reports` | actif | `{targetType: post\|comment\|spot\|user, targetId, postId? (obligatoire pour un commentaire), reason: spam\|inappropriate\|wrong_info\|duplicate\|other, details? ≤500}` | **201** `{id, autoHidden}` ; **200** `{id, autoHidden: false}` si déjà signalé | 404 cible, 422 (son propre contenu, valeurs) |

Id déterministe `<targetType>_<targetId>_<reporterId>`. Au seuil `settings/moderation.autoHideThreshold` (3 par défaut, 0 = désactivé) de signaleurs ouverts distincts, le post est masqué (`hiddenBy: "auto"`) et la réponse contient `autoHidden: true`.

## Abonnements

| Méthode et chemin | Qui | Succès | Erreurs |
|---|---|---|---|
| `PUT /users/{uid}/follow` | actif | 200 `{following: true, followerCount}` (idempotent) | 404, 422 soi-même |
| `DELETE /users/{uid}/follow` | actif | 200 `{following: false, followerCount}` | 404, 422 |

Document `follows/{followerId}_{followedId}` = `{followerId, followedId, createdAt}`.

## Messagerie

| Méthode et chemin | Qui | Corps | Succès | Erreurs |
|---|---|---|---|---|
| `POST /conversations` | actif | `{participantIds: [uid…], name?}` | **201** `{id}` ; **200** `{id}` si le 1-à-1 existe | 404 utilisateur, 422 |
| `POST /conversations/{id}/messages` | participant actif | exactement un de `{text 1–1000}`, `{spotId}`, `{postId}` | **201** `{id}` | 403 `not_participant`, 404 cible, 422 |
| `POST /conversations/{id}/read` | participant | — | **204** | 403 `not_participant`, 404 |
| `POST /conversations/{id}/leave` | participant d'un groupe | — | **204** | 403, 404, 422 (pas un groupe) |

- Moi + 1 personne → 1-à-1, id **`dm_<uidMin>_<uidMax>`** (ordre alphabétique), retrouvé s'il existe. Moi + 2 à 19 → groupe, `name` (1–50) obligatoire, id automatique.
- `conversations/{id}` = `{participants, isGroup, name, createdBy, lastMessage {preview, from, createdAt} | null, lastReadAt {uid: timestamp}, createdAt, updatedAt}`.
- `messages/{mid}` = `{from, text? | spotId? | postId?, createdAt}`. Envoyer un message avance aussi `lastReadAt[expéditeur]`.
- Lecture côté app : `where('participants', arrayContains: monUid).orderBy('updatedAt', descending: true)`.
- Non lu pour moi : `from != moi && createdAt > lastReadAt[moi]`. « Vu » : `lastReadAt[autre] >= createdAt` de mon dernier message.

## Notifications

Créées uniquement par l'API dans `users/{destinataire}/notifications/{id}` :
`{type, actorId, postId, spotId, text, value, read: false, createdAt}` ; jamais à soi-même.

| type | Déclencheur | Champs utiles | id |
|---|---|---|---|
| `like` | J'aime d'un post | actorId, postId | `like_<acteur>_<postId>` |
| `comment` | commentaire sur mon post | actorId, postId, text (100 car.) | auto |
| `mention` | `@pseudo` dans une légende ou un commentaire | actorId, postId, text | auto |
| `follow` | abonnement | actorId | `follow_<acteur>` |
| `rating` | note de mon spot (1re note ou changement) | actorId, spotId, value | auto |
| `edit_approved` / `edit_rejected` | décision sur ma proposition | actorId, spotId (+ text = motif si refus) | auto |
| `report_resolved` | mon signalement traité | actorId null, postId ou spotId (selon la cible) | auto |

Le propriétaire passe lui-même `read` à `true` dans Firestore (seul champ modifiable).

## Notifications push (FCM)

| Méthode et chemin | Qui | Corps | Succès | Erreurs |
|---|---|---|---|---|
| `PUT /me/devices/{token}` | connecté | `{platform: "android"\|"ios"\|"web"}` | **204** (idempotent) | 422 jeton invalide (20–4096 car., sans `/`) |
| `DELETE /me/devices/{token}` | connecté | — | **204** | 422 |

- Document `users/{uid}/devices/{token}` = `{platform, updatedAt}`, écrit par l'API seulement (illisible par le client : règle par défaut SEC-34).
- Chaque notification créée (les 8 types ci-dessus) et chaque message envoyé (aux autres participants) part en push vers tous les appareils du destinataire (`server/push.py`), dans sa langue (`users/{uid}.language`, FR par défaut). Envoi en arrière-plan : un échec n'est que journalisé. Les jetons refusés par FCM (`UnregisteredError`, `SenderIdMismatchError`) sont supprimés. Avec les émulateurs, rien n'est envoyé (log).
- Message FCM « notification + data » : `notification {title, body}` ; `data` (chaînes) = `{type, route, title, body, postId?, spotId?, actorId?, conversationId?}` ; Android `priority: high`, canal `social` (notifications) ou `messages` (messagerie), `tag` et `collapse_key` = id de la conversation ; iOS `thread-id` = id de la conversation.
- `type` : un des 8 types de notification ou `message`. `route` (chemin go_router à ouvrir au toucher) : `/post/<id>` (like, comment, mention, report_resolved d'un post), `/spot/<id>` (rating, edit_approved, edit_rejected, report_resolved d'un spot), `/user/<acteur>` (follow), `/messages/<convId>` (message), `/notifications` sinon.
- Titre et corps : notification → titre « SpotShare », corps « Léa a aimé votre post « Canal Saint-Martin ». » (nom de l'acteur, titre du spot) ; message 1-à-1 → titre = expéditeur, corps = texte (120 car.) ou « A partagé un spot/post » ; groupe → titre = nom du groupe, corps « Léa : texte ».

## Back-office (Mod sauf mention Admin)

| Méthode et chemin | Corps | Succès | Erreurs |
|---|---|---|---|
| `POST /admin/suggestions/{id}/approve` | — | 200 `{id, status: "approved"}` | 404, 409 (déjà traitée, fiche changée, spot disparu) |
| `POST /admin/suggestions/{id}/reject` | `{reason 1–500}` | 200 `{id, status: "rejected"}` | 404, 409, 422 |
| `POST /admin/posts/{id}/hide` | — | 200 `{id, hidden: true}` (signalements → resolved) | 404 |
| `POST /admin/posts/{id}/unhide` | — | 200 `{id, hidden: false}` (signalements ouverts → dismissed) | 404 |
| `POST /admin/reports/dismiss` | `{targetType, targetId}` | 200 `{dismissed: n}` | 422 |
| `POST /admin/reports/resolve` | `{targetType, targetId}` | 200 `{resolved: n}` | 422 |
| `POST /admin/spots/{id}/merge` | `{targetId}` | 200 `{into, movedPosts, distanceM}` | 404, 409 (déjà fusionné), 422 (lui-même) |
| `POST /admin/users/{uid}/suspend` | `{reason? ≤500}` | 200 `{uid, status: "suspended"}` | 403 `forbidden_role` (un modérateur sur un modérateur/admin), 404, 422 soi-même |
| `POST /admin/users/{uid}/reactivate` | — | 200 `{uid, status: "active"}` | idem |
| `PUT /admin/users/{uid}/role` | **Admin** `{role: user\|moderator\|admin}` | 200 `{uid, role}` | 404, 409 (dernier admin), 422 |
| `PUT /admin/settings/moderation` | **Admin** `{autoHideThreshold: 0..20}` | 200 `{autoHideThreshold}` | 422 |
| `GET /admin/stats` | — | 200 (voir ci-dessous) | — |

- Modifier un spot : `PATCH /spots/{id}` (un modérateur peut tout modifier, journal `edit_spot`).
- Supprimer un commentaire : `DELETE /posts/{pid}/comments/{cid}` (journal `delete_comment`). Supprimer un post : `DELETE /posts/{id}` (journal `delete_post`).
- Chaque action ferme les signalements ouverts de la cible et notifie les signaleurs (`report_resolved`), puis écrit `auditLog/{id}` = `{actorId (uid ou "system"), action, targetType, targetId, details, createdAt}`.
- Actions du journal : `approve_edit, reject_edit, hide_post, unhide_post, auto_hide_post, delete_post, delete_comment, suspend_user, reactivate_user, merge_spots, dismiss_report, resolve_report, edit_spot, delete_spot, change_role, update_settings`.
- Fusion : posts déplacés, notes réunies (la note de la cible gagne en cas de doublon), favoris déplacés sans doublon, source `status: "merged", mergedInto`, propositions de la source refusées (`spot_merged`). `distanceM` sert à l'avertissement au-delà de 200 m (décision 28) ; l'app peut aussi le calculer avant.

`GET /admin/stats` :

```json
{
  "kpis": {"users": 7, "spots": 12, "posts": 17, "videoPosts": 7, "openReports": 3, "openReportTargets": 2, "pendingSuggestions": 3},
  "activity14d": [{"date": "2026-12-11", "posts": 0, "users": 0}, "… 14 jours, du plus ancien à aujourd'hui (Europe/Paris)"],
  "topSpots": [{"id": "s4", "title": "…", "category": "park", "postCount": 2, "ratingCount": 402, "ratingAverage": 4.9, "coverUrl": "…"}]
}
```

`spots` compte les spots actifs ; `posts` inclut les posts masqués ; `topSpots` = 5 spots triés par `postCount` puis `ratingCount`.

## Autres

| Méthode et chemin | Succès |
|---|---|
| `GET /health` | 200 `{status: "ok"}` (sans jeton) |
| `GET /geocode/search?q=…&lang=fr\|en` | 200 `[{label, lat, lng}]` (5 au plus), 502 si Geoapify ne répond pas |
| `GET /geocode/reverse?lat=…&lng=…&lang=fr\|en` | 200 `{label, lat, lng}` ou `null` |
| `GET /uploads/<fichier>` | le fichier (sans jeton) |

v1 conservé : `POST /spots/{id}/comments`, `DELETE /spots/{id}/comments/{cid}`, `POST /photos`.

## Écritures directes autorisées au client (firestore.rules)

- `users/{monUid}` : créer avec `displayName, bio, avatarUrl, language, themeMode, createdAt` ; modifier seulement `displayName, bio, avatarUrl, language, themeMode`.
- `users/{monUid}/favorites/{spotId}` : `{spotId (= id du document), createdAt}` ; lecture et suppression.
- `users/{monUid}/notifications/{id}` : modifier seulement `read` (booléen).

Tout le reste est en lecture seule pour le client. Lectures restreintes : posts masqués (auteur et Mod), conversations et messages (participants), `editSuggestions` (auteur et Mod), `reports` (signaleur et Mod), `auditLog` et `settings` (Mod).

## Comptes de démo (émulateurs)

`<uid>@spotshare.test` pour `me` (Elias, admin), `lea` (modératrice), `yanis`, `sarah`, `tom`, `nina`, `spam` (suspendu). Mot de passe : `TEST_PASSWORD` dans `scripts/seed_data.py`.
