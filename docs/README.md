# SpotShare : spécification de référence des règles métier et contraintes

> Document de référence pour écrire les tests unitaires, widget, API et règles Firestore, et pour détecter les régressions.
> Sources : `Consignes détaillées.pdf` (Sujet 1), `CLAUDE.md`, `maquettes/BRIEF.md` (**modèle produit v2**), `maquettes/assets/data.js` (données et helpers v2), `server/`, `firestore.rules`, `app/lib/`, `app/test/`.
> État du code constaté le 2026-12-11. **Modèle produit v2 décidé le 2026-12-11** : un *spot* est un lieu, un *post* est une publication (1 à 10 médias, photos et/ou vidéos ≤ 60 s) rattachée à un spot. Le serveur et les règles Firestore sont encore en **v1** (le spot porte ses photos ; ni posts, ni vidéos, ni messagerie, ni modération) : toute règle v2 est ⬜ tant qu'elle n'est pas implémentée.
> **Mise à jour 2026-12-24** : l'API v2 (`server/API_V2.md`) et les règles Firestore v2 sont implémentées et testées contre les émulateurs (`tool/dev.sh test`) ; les règles côté API sont passées à ✅ (🟡 quand il reste la partie app).

## Sommaire

1. [Objet et mode d'emploi](#1-objet-et-mode-demploi)
2. [Glossaire et modèle de données](#2-glossaire-et-modèle-de-données) (v1 actuel, puis **modèle v2** en §2.5 à §2.7)
3. [Règles métier par domaine](#3-règles-métier-par-domaine) : AUTH, PROF, SPOT, NOTE, COM, FAV, PHOTO, GEO, FEED, DET, OFF, SHARE, PREF, API, SEC, puis v2 : POST, MEDIA, MOD, ROLE, MSG, NOTIF, FOLLOW, SEARCH, BO, NAV
4. [Contraintes non fonctionnelles (notées)](#4-contraintes-non-fonctionnelles-notées)
5. [Matrice de tests](#5-matrice-de-tests)
6. [Scénarios de non-régression end-to-end](#6-scénarios-de-non-régression-end-to-end)
7. [⚠️ Écarts constatés](#7-️-écarts-constatés)
8. [Décisions prises et points à trancher](#8-décisions-prises-et-points-à-trancher)

---

## 1. Objet et mode d'emploi

### 1.1 Convention d'identifiants

- Format : `<DOMAINE>-<NN>`, par exemple `SPOT-03`. Les identifiants sont **stables** : on ne renumérote jamais. Une règle supprimée est marquée ~~barrée~~ « retirée », et une nouvelle règle prend le numéro libre suivant.
- **Passage au modèle v2** : une règle rendue obsolète par la v2 est ~~barrée~~ avec la mention « remplacé par X ». Elle reste lisible parce qu'elle décrit encore le code v1 en place : ses tests restent valides jusqu'à la migration, puis on les supprime. Une règle ⬜ (pas encore codée) que la v2 ajuste seulement est corrigée sur place.
- Les tests citent l'ID en tête de leur nom :
  ```dart
  test('[SPOT-03] le titre doit faire 3 à 80 caractères', () { ... });
  ```
  ```python
  def test_spot_03_titre_3_a_80_caracteres(client): ...   # pytest : ID en snake_case
  ```
- Un test peut couvrir plusieurs règles : `[NOTE-04][NOTE-06] ...`.
- Pour retrouver la couverture d'une règle : `grep -rn "SPOT-03" app/test server/tests tests/firestore`.

| Préfixe | Domaine |
|---|---|
| AUTH | Authentification, session, redirections |
| PROF | Profil utilisateur |
| SPOT | Spot = **lieu** : création, suppression, édition directe, anti-doublon, couverture, compteurs |
| NOTE | Notation 1 à 5 d'un **spot** |
| COM | Commentaires d'un **post** (sur un spot en v1) |
| FAV | Favoris = **signets de spot** (distincts des J'aime de post depuis la v2) |
| PHOTO | Envoi, stockage et suppression des images (avatars et images de post) |
| GEO | Distance, rayon, carte, clustering, géocodage, **repère de carte** (signet de carte) |
| FEED | Accueil et flux immersif de **posts** |
| DET | Page Spot, page Post |
| OFF | Hors-ligne et synchronisation (file de posts, avec spot neuf éventuel) |
| SHARE | Partage externe, partage en conversation, deep links |
| PREF | Préférences (mode, palette, langue) |
| API | Contrat HTTP et client `ApiClient` |
| SEC | Règles de sécurité Firestore (v1 et v2) |
| POST | **v2** Post : publication, J'aime, légende, mentions, parcours de création |
| MEDIA | **v2** Médias d'un post : images et vidéos ≤ 60 s, envoi, lecture |
| MOD | **v2** Propositions de modification, signalements, actions de modération, journal d'audit |
| ROLE | **v2** Rôles `user` / `moderator` / `admin`, statut `active` / `suspended` |
| MSG | **v2** Messagerie 1-à-1 et groupes |
| NOTIF | **v2** Notifications |
| FOLLOW | **v2** Abonnements entre utilisateurs |
| SEARCH | **v2** Recherche Spots / Posts / Utilisateurs / Tags |
| BO | **v2** Écrans du back-office (modérateurs et admins) |
| NAV | **v2** Navigation (barre du haut, onglets, routes) |
| NF | Contraintes non fonctionnelles notées |

### 1.2 Statut de chaque règle

| Statut | Signification |
|---|---|
| ✅ | Implémenté. La référence `fichier:ligne` pointe le code qui fait foi. |
| 🟡 | Partiel : une partie est faite, ou c'est assuré par un SDK sans code ni test explicite. |
| ⬜ | À implémenter. Si la règle n'est fixée par aucune source, elle porte la mention **proposition** et doit être validée par l'équipe. |

Les chemins sont relatifs à la racine du dépôt. Pour le serveur, `server/` est sous-entendu quand le chemin commence par `entities/`, `routes/`, `repositories/`, `storage.py` ou `auth.py`.

### 1.3 Niveau de test

| Code | Niveau | Outil |
|---|---|---|
| **U** | Unitaire (validateur, entité, use case, repository, provider) | `flutter_test`, fakes de `app/test/helpers/fakes.dart` |
| **W** | Widget | `testWidgets`, `ProviderScope(overrides: ...)` |
| **A** | API | pytest + `fastapi.testclient.TestClient`, override de `get_current_user`, faux repositories |
| **R** | Règles Firestore | émulateur Firestore + `@firebase/rules-unit-testing` |
| **I** | Intégration de bout en bout | `integration_test` sur un appareil, ou émulateurs Firebase et API locale |

---

## 2. Glossaire et modèle de données

### 2.1 Glossaire

| Terme | Définition |
|---|---|
| Spot | **Lieu** partagé : café, point de vue, street art, restaurant, parc ou autre. En v2, il ne porte plus de média : il regroupe les posts publiés à cet endroit. |
| Post (v2) | **Publication** : 1 à 10 médias (photos et/ou vidéos ≤ 60 s) et une légende ≤ 2200, rattachée à **exactement un** spot. |
| Média (v2) | Élément d'un post : `image` (≤ 5 Mio) ou `video` (≤ 60 s, ≤ 50 Mio, avec une image `poster`). |
| Auteur | Utilisateur dont l'`uid` est égal à `authorId` d'un spot, d'un post ou d'un commentaire. L'auteur d'un spot est son **créateur** (`createdBy` dans `data.js`). |
| Note (Rating) | Entier de 1 à 5 sur un **spot**. Une note par utilisateur et par spot, modifiable. |
| J'aime (Like, v2) | Marque d'un utilisateur sur un **post**. Compteur `likeCount`. |
| Favori / signet de spot | Spot enregistré par un utilisateur (icône signet). Ce n'est **pas** un J'aime (décision v2, voir §8.1). |
| Repère de carte (v2) | « Signet » posé sur la carte (appui long) avec un rayon de 100 m à 10 km. À ne pas confondre avec le signet de spot. |
| Couverture (v2) | Premier média (ou son `poster` si c'est une vidéo) du post visible **le plus aimé** du spot. |
| Masqué (hidden, v2) | Post retiré de l'affichage public par un modérateur ou par le masquage automatique. Il n'est pas supprimé. |
| Modérateur (v2) | Utilisateur de rôle `moderator` ou `admin` (`isModerator`, `data.js:198`). |
| Suspendu (v2) | Utilisateur de statut `suspended` : il lit, mais ne publie pas, ne commente pas et n'envoie pas de message. |
| Proposition de modification (v2) | Diff champ par champ (`from` → `to`) et raison, soumis par un utilisateur qui ne peut pas modifier le spot directement. |
| Fusion (v2) | Action de modération : les posts d'un spot doublon passent sur le spot conservé, et les compteurs sont recalculés. |
| En attente (pending) | Post (et éventuellement son spot neuf) créé hors-ligne et pas encore accepté par l'API. |
| API | Serveur FastAPI (`https://hainu.fr/spotshare/api`). Seul écrivain de `spots/**`. |
| `PUBLIC_URL` | URL publique de l'API (variable `.env`). Les photos valides commencent par `PUBLIC_URL/uploads/`. |
| Jeton | Firebase ID token (JWT), envoyé dans `Authorization: Bearer <jeton>`. |

### 2.2 Chemins Firestore

| Chemin | ID du document | Écrit par |
|---|---|---|
| `spots/{spotId}` | UUID généré par l'app (ou uuid4 serveur s'il est absent) | API uniquement |
| `spots/{spotId}/comments/{commentId}` | ID automatique Firestore | API uniquement |
| `spots/{spotId}/ratings/{uid}` | uid du votant | API uniquement |
| `users/{uid}` | uid Firebase Auth | le propriétaire (client) |
| `users/{uid}/favorites/{spotId}` | id du spot | le propriétaire (client) |

### 2.3 Nommage JSON

- JSON (API) et Firestore : **camelCase** (`photoUrls`, `ratingAverage`, `authorId`).
- Python : snake_case. La conversion se fait par `alias_generator=to_camel` (`entities/spot.py:27`). Avec `populate_by_name=True`, l'API accepte **aussi** `photo_urls` en entrée.
- Réponses API : `{"id"}`, `{"url"}`, `{"ratingCount","ratingAverage"}` (`entities/rating.py:11-12`), `Place {"label","lat","lng"}`.

### 2.4 Entités

#### Spot : `spots/{id}`. Validation dans `entities/spot.py`, document construit par `to_firestore` (`:51-61`)

| Champ | Type | Contrainte | Source |
|---|---|---|---|
| `id` (ID du doc, absent des champs) | UUID (chaîne) | UUID valide, sinon 422. Optionnel (uuid4 serveur). Normalisé en minuscules. | `spot.py:30` |
| `title` | string | trimé, 3 à 80 caractères | `spot.py:27,31` |
| `description` | string | trimé, 0 à 2000 caractères, défaut `""` | `spot.py:32` |
| `category` | enum | `cafe`, `viewpoint`, `street_art`, `restaurant`, `park`, `other` (sensible à la casse) | `spot.py:11-17,33` |
| `address` | string | trimé, 0 à 200 caractères, défaut `""` | `spot.py:34` |
| `location.lat` | number | −90 ≤ lat ≤ 90 | `spot.py:21` |
| `location.lng` | number | −180 ≤ lng ≤ 180 | `spot.py:22` |
| `tags` | string[] | au plus 10 éléments **avant** normalisation, puis trim, minuscules et suppression des vides. Défaut `[]`. | `spot.py:36,39-42` |
| `photoUrls` | string[] | 1 à 6 URLs, toutes préfixées par `PUBLIC_URL/uploads/` | `spot.py:37,44-49`, `storage.py:36-37` |
| `authorId` | string | uid du jeton | `spot.py:55` |
| `authorName` | string | claim `name` du jeton, sinon `email`, sinon `"Anonyme"` | `auth.py:32` |
| `ratingCount` | int | ≥ 0, initialisé à 0 | `spot.py:57` |
| `ratingSum` | int | ≥ 0, initialisé à 0 | `spot.py:58` |
| `ratingAverage` | number | 0 à 5 avec 1 décimale, initialisé à 0 | `spot.py:59` |
| `commentCount` | int | ≥ 0, initialisé à 0 | `spot.py:60` |
| `createdAt` | timestamp | horodatage serveur Firestore | `spot_repository.py:22` |

#### Comment : `spots/{id}/comments/{cid}`

| Champ | Type | Contrainte | Source |
|---|---|---|---|
| `text` | string | trimé, 1 à 500 caractères | `entities/comment.py:6-8` |
| `authorId` | string | uid du jeton | `comment.py:13` |
| `authorName` | string | comme pour Spot | `comment.py:14` |
| `authorAvatarUrl` | string \| null | claim `picture` du jeton | `comment.py:15`, `auth.py:33` |
| `createdAt` | timestamp | horodatage serveur | `comment_repository.py:23` |

#### Rating : `spots/{id}/ratings/{uid}`

| Champ | Type | Contrainte | Source |
|---|---|---|---|
| `value` | int | 1 à 5 | `entities/rating.py:6` |
| `updatedAt` | timestamp | horodatage serveur, mis à jour à chaque note | `spot_repository.py:51` |

#### Profil utilisateur : `users/{uid}`

| Champ | Type | Contrainte (règles) | Écrit à la création par l'app |
|---|---|---|---|
| `displayName` | string | ≤ 50 (`firestore.rules:36-37`) | nom Auth, sinon préfixe de l'email, sinon `""`, tronqué à 50 (`auth_repository_impl.dart:76-80`) |
| `bio` | string | ≤ 300 (`firestore.rules:38-39`) | non écrit |
| `avatarUrl` | string | aucune contrainte de type | photo Google si présente (`user_profile_dto.dart:24`) |
| `language` | string | aucune contrainte | `fr` ou `en` (`auth_controller.dart:69-74`) |
| `themeMode` | string | aucune contrainte | `system`, `light` ou `dark` |
| `createdAt` | timestamp | aucune contrainte | `FieldValue.serverTimestamp()` |

Aucune autre clé n'est acceptée (`firestore.rules:35`). Les champs `handle` et `email` de la maquette (`data.js:42-48`) sont donc **refusés**.

#### Favori : `users/{uid}/favorites/{spotId}`

| Champ | Type | Contrainte |
|---|---|---|
| (ID) | string | id du spot |
| `createdAt` | timestamp | **proposition** : `serverTimestamp()`. Pas de schéma imposé par les règles. |

#### Place (géocodage) : `entities/place.py`

`{label: string, lat: float, lng: float}`. `label` vient de `formatted` de Geoapify, et `lng` de `lon` (`routes/geocode.py:30`).

> Les sections 2.2 à 2.4 décrivent le **modèle v1 en place** (serveur et règles actuels). Les sections 2.5 à 2.7 décrivent le **modèle v2 cible**. Tout ce qui suit est ⬜ et **proposition** quand `BRIEF.md` et `data.js` ne fixent pas la valeur.

### 2.5 Modèle v2 : chemins Firestore

#### Où ranger les posts : `spots/{spotId}/posts/{postId}` ou `posts/{postId}` avec `spotId` ?

| Critère | Sous-collection `spots/{id}/posts/{id}` | Collection racine `posts/{id}` + champ `spotId` |
|---|---|---|
| Flux Accueil et Immersif (tous les posts, `createdAt` décroissant) | `collectionGroup('posts')`, avec un index de groupe et une règle `match /{path=**}/posts/{id}` | Simple requête sur `posts` |
| Posts d'un utilisateur (profil) | `collectionGroup` + `where authorId` | `where authorId` |
| Posts d'un spot (page Spot) | Lecture directe de la sous-collection | `where spotId == X` (index composite `spotId` + `hidden` + `createdAt`) |
| **Fusion de spots** (MOD-15) | Il faut **copier puis supprimer** chaque post, avec ses `likes` et `comments` : l'ID et le chemin changent, et les liens `/post/<id>`, les messages partagés et les notifications pointent dans le vide | On met à jour **un champ** : `spotId` |
| Deep link, message, notification vers un post | Il faut connaître le `spotId` en plus du `postId` | Le `postId` suffit |
| Suppression d'un spot | `recursive_delete` emporte les posts | Requête `where spotId`, puis suppression par lots |

**Recommandation : collection racine `posts/{postId}` avec `spotId`.** Le flux, le profil, la recherche et la fusion sont les opérations fréquentes ou délicates, et elles deviennent toutes de simples requêtes ou un changement de champ. Le seul coût est la suppression en cascade d'un spot, qui est rare et faite par l'API. C'est aussi plus facile à expliquer pendant la soutenance.

#### Chemins v2

| Chemin | ID du document | Écrit par |
|---|---|---|
| `spots/{spotId}` | UUID généré par l'app | API |
| `spots/{spotId}/ratings/{uid}` | uid du votant | API |
| `posts/{postId}` | UUID généré par l'app (idempotence hors-ligne) | API |
| `posts/{postId}/likes/{uid}` | uid de l'utilisateur | API |
| `posts/{postId}/comments/{commentId}` | ID automatique | API |
| `users/{uid}` | uid Firebase Auth | le propriétaire pour les champs éditables ; l'API pour `role`, `status`, `handle` et les compteurs |
| `users/{uid}/favorites/{spotId}` | id du spot | le propriétaire (client) |
| `users/{uid}/notifications/{notifId}` | déterministe pour like et follow (NOTIF-05), sinon automatique | API ; le propriétaire ne modifie que `read` |
| `handles/{handle}` | pseudo en minuscules | API (unicité, PROF-14) |
| `follows/{followerId}_{followedId}` | concaténation des deux uid | API |
| `conversations/{convId}` | `dm_<uidMin>_<uidMax>` pour un 1-à-1, sinon automatique | API |
| `conversations/{convId}/messages/{msgId}` | ID automatique | API |
| `editSuggestions/{id}` | ID automatique | API |
| `reports/{targetType}_{targetId}_{reporterId}` | déterministe (un signalement par personne et par cible, MOD-09) | API |
| `auditLog/{id}` | ID automatique | API (jamais modifié ni supprimé) |
| `settings/moderation` | fixe | API (admin) |

Disparaissent avec la migration : `spots/{id}.photoUrls`, `spots/{id}.commentCount` et `spots/{id}/comments/*` (les commentaires passent sur les posts).

### 2.6 Modèle v2 : entités

#### Spot v2 : `spots/{id}`

| Champ | Type | Contrainte |
|---|---|---|
| `title`, `description`, `category`, `address`, `location`, `tags` | | inchangés (SPOT-03 à SPOT-08) |
| `authorId`, `authorName` | string | créateur du spot (`createdBy` dans `data.js:57-70`). **Proposition** : garder le nom `authorId` côté Firestore pour éviter une migration |
| `ratingCount`, `ratingSum`, `ratingAverage` | int, int, number | inchangés (NOTE-*) |
| `ratingHistogram` | map `{"1".."5": int}` | répartition des notes, mise à jour dans la transaction de note (NOTE-12, proposition) |
| `postCount` | int ≥ 0 | nombre de posts **visibles** (non masqués) du spot, dénormalisé (SPOT-26) |
| `coverUrl`, `coverPostId` | string \| null | couverture (SPOT-25) |
| `status` | `active` \| `merged` | `merged` après une fusion (SPOT-27) |
| `mergedInto` | string \| null | id du spot conservé si `status = merged` |
| `createdAt`, `updatedAt` | timestamp | horodatage serveur |

#### Post : `posts/{id}`

| Champ | Type | Contrainte |
|---|---|---|
| `spotId` | string | spot existant et `active` (POST-02) |
| `authorId`, `authorName`, `authorAvatarUrl` | string | depuis le jeton et le profil |
| `media` | `Media[]` | 1 à 10 éléments, ordre choisi par l'utilisateur (MEDIA-07) |
| `caption` | string | trimée, 0 à 2200 caractères (POST-04) |
| `hashtags` | string[] | extraits de la légende (`#mot`), minuscules, sans doublon (POST-14, proposition) |
| `mentions` | string[] | uid des `@pseudo` reconnus (POST-13) |
| `likeCount`, `commentCount` | int ≥ 0 | compteurs dénormalisés |
| `hidden` | bool | `false` à la création |
| `hiddenBy`, `hiddenAt` | `"auto"` \| uid, timestamp | renseignés au masquage (MOD-10, MOD-12) |
| `createdAt` | timestamp | horodatage serveur |

#### Media (élément de `posts/{id}.media`)

| Champ | Type | Contrainte |
|---|---|---|
| `type` | `image` \| `video` | déduit de l'extension de l'URL (MEDIA-01) |
| `url` | string | `PUBLIC_URL/uploads/<uid>_<uuid>.(jpg\|png\|webp\|mp4\|webm)`, fichier de l'auteur |
| `posterUrl` | string | obligatoire pour une vidéo : image affichée avant la lecture (`poster` dans `data.js:18`) |
| `durationSec` | number | vidéo seulement, 0 < d ≤ 60 (mesurée par le serveur) |
| `width`, `height` | int | **proposition** : pour réserver la place avant le chargement |

Constantes (`MEDIA_RULES`, `data.js:29`) : `maxItems = 10`, `maxVideoSeconds = 60`, `maxImageMb = 5`, `maxVideoMb = 50`.

#### Like : `posts/{id}/likes/{uid}`

`{createdAt}`. Le document existe si et seulement si l'utilisateur aime le post.

#### Comment v2 : `posts/{id}/comments/{cid}`

Mêmes champs qu'en v1 (`text` 1 à 500, `authorId`, `authorName`, `authorAvatarUrl`, `createdAt`), plus `mentions: string[]`.

#### Profil v2 : `users/{uid}`

| Champ | Écrit par | Contrainte |
|---|---|---|
| `displayName`, `bio`, `avatarUrl`, `language`, `themeMode`, `createdAt` | le propriétaire | comme en v1 (PROF-04, PROF-05, PROF-09, PROF-10) |
| `handle` | API | unique, `^[a-z0-9._]{3,30}$` (PROF-14, proposition) |
| `role` | API (admin seulement) | `user` (défaut) \| `moderator` \| `admin` (`data.js:40`). Copie d'affichage du custom claim `role` (ROLE-01) |
| `status` | API (modérateur ou admin) | `active` (défaut) \| `suspended` |
| `suspendedAt`, `suspendedReason` | API | renseignés à la suspension |
| `postCount`, `spotCount`, `followerCount`, `followingCount` | API | compteurs ≥ 0 (PROF-17) |

#### Favori v2 : `users/{uid}/favorites/{spotId}`

`{spotId, createdAt}`. Le champ `spotId` (en plus de l'ID) permet à l'API de retrouver tous les favoris d'un spot par `collectionGroup('favorites').where('spotId', '==', X)` lors d'une fusion ou d'une suppression (FAV-09).

#### Follow : `follows/{followerId}_{followedId}`

`{followerId, followedId, createdAt}`.

#### Conversation : `conversations/{id}`

| Champ | Type | Contrainte |
|---|---|---|
| `participants` | string[] | 2 uid distincts pour un 1-à-1, 3 à 20 pour un groupe (MSG-01, MSG-02) |
| `isGroup` | bool | |
| `name` | string \| null | obligatoire pour un groupe, 1 à 50 caractères trimés |
| `lastReadAt` | map uid → timestamp | dernier passage de chaque participant (MSG-07 à MSG-09) |
| `lastMessage` | `{preview, from, createdAt}` | pour la liste des conversations |
| `createdBy`, `createdAt`, `updatedAt` | | |

#### Message : `conversations/{id}/messages/{mid}`

`{from, text?, spotId?, postId?, createdAt}`. Exactement un des trois contenus `text` (1 à 1000 caractères, proposition), `spotId` ou `postId` (MSG-03).

#### Notification : `users/{uid}/notifications/{nid}`

| Champ | Type | Contrainte |
|---|---|---|
| `type` | enum | `like`, `comment`, `follow`, `rating`, `mention`, `edit_approved`, `edit_rejected`, `report_resolved` (`data.js:146`) |
| `actorId` | string \| null | null pour `report_resolved` |
| `postId`, `spotId` | string \| null | cible |
| `text`, `value` | string, int | extrait du commentaire ou de la mention, note donnée |
| `read` | bool | `false` à la création |
| `createdAt` | timestamp | |

#### EditSuggestion : `editSuggestions/{id}`

| Champ | Type | Contrainte |
|---|---|---|
| `spotId`, `authorId` | string | |
| `changes` | map champ → `{from, to}` | champs autorisés : `title`, `description`, `category`, `address`, `location`, `tags`. `from` = valeur au moment de la soumission |
| `reason` | string | 0 à 500 caractères (la donnée `e5` a une raison vide) |
| `status` | `pending` \| `approved` \| `rejected` | `pending` à la création |
| `reviewedBy`, `reviewedAt`, `rejectReason` | | renseignés à la décision |
| `createdAt` | timestamp | |

#### Report : `reports/{targetType}_{targetId}_{reporterId}`

| Champ | Type | Contrainte |
|---|---|---|
| `targetType` | `post` \| `comment` \| `spot` \| `user` | `data.js:169` |
| `targetId` | string | |
| `postId` | string | obligatoire si `targetType = comment` (chemin du commentaire) |
| `reporterId` | string | |
| `reason` | `spam` \| `inappropriate` \| `wrong_info` \| `duplicate` \| `other` | |
| `details` | string | 0 à 500 caractères |
| `status` | `open` \| `resolved` \| `dismissed` | `open` à la création |
| `resolvedBy`, `resolvedAt`, `resolution` | | action appliquée (MOD-12) |
| `createdAt` | timestamp | |

#### AuditLog : `auditLog/{id}`

`{actorId (uid ou "system"), action, targetType, targetId, details (map), createdAt}`. Actions : voir MOD-17. Jamais modifié ni supprimé.

#### Réglages de modération : `settings/moderation`

`{autoHideThreshold: int}`, défaut **3** ; 0 désactive le masquage automatique (MOD-18).

### 2.7 Rôles : où les stocker

**Proposition** : le rôle fait foi dans un **custom claim** Firebase Auth `role` (posé par l'API avec l'Admin SDK, gratuit sur Spark). Les règles Firestore le lisent sans coût (`request.auth.token.role`). Il est recopié dans `users/{uid}.role` pour l'affichage. Le **statut** `suspended` est lu par l'API dans `users/{uid}.status` à chaque écriture, pour que la suspension soit immédiate : un claim ne change qu'au rafraîchissement du jeton, jusqu'à une heure plus tard (ROLE-07).

---

## 3. Règles métier par domaine

Colonnes : **ID** | **Règle (énoncé testable, résultat attendu)** | **Statut et référence** | **Niveau**.

### 3.1 AUTH : authentification, session, redirections

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| AUTH-01 | **Email** : la valeur est trimée. Vide → `required`. Ne respecte pas `^[^@\s]+@[^@\s]+\.[^@\s]+$` → `invalidEmail`. Vecteurs : `''`→required, `'   '`→required, `'alice'`→invalid, `'alice@example'`→invalid, `'a b@c.fr'`→invalid, `'a@@b.fr'`→invalid, `'a@b.c'`→null, `' alice@example.com '`→null | ✅ `auth_validators.dart:18-25` | U |
| AUTH-02 | **Mot de passe** : non trimé. Vide → `required`. Moins de 6 caractères → `passwordTooShort`. Vecteurs : `''`→required, `'12345'`→tooShort, `'123456'`→null, `'      '` (6 espaces)→null | ✅ `auth_validators.dart:13,27-34` | U |
| AUTH-03 | **Confirmation** : null ou vide → `required`. Différente du mot de passe (comparaison exacte, sensible à la casse) → `passwordsDoNotMatch` | ✅ `auth_validators.dart:36-40` | U |
| AUTH-04 | **Nom affiché (inscription)** : trimé. Vide → `required`. Plus de 50 caractères → `displayNameTooLong` (50 accepté, 51 refusé). Le champ a `maxLength: 50` | ✅ `auth_validators.dart:16,42-49`, `register_form.dart:56` | U, W |
| AUTH-05 | Chaque code d'erreur de champ est traduit en FR et en EN (ex. FR « Ce champ est obligatoire », EN « This field is required ») | ✅ `auth_field_error_message.dart:6-16` | W |
| AUTH-06 | Validation en temps réel (`AutovalidateMode.onUserInteraction`). Un formulaire invalide n'appelle **aucun** use case | ✅ `login_form.dart:32,45`, `register_form.dart:33,49` | W |
| AUTH-07 | **Inscription** : `displayName` et email trimés (pas le mot de passe). Création du compte, `updateDisplayName`, puis rafraîchissement forcé du jeton (pour que l'API voie le claim `name`), puis `createProfileIfMissing` | ✅ `sign_up_with_email.dart:18-27`, `auth_remote_data_source.dart:68-80` | U |
| AUTH-08 | **Connexion email** : email trimé, puis création du profil s'il manque. Si la connexion échoue, aucun profil n'est créé | ✅ `sign_in_with_email.dart:18-27` | U |
| AUTH-09 | **Google** : ouverture du sélecteur, puis `signInWithCredential`, puis création du profil s'il manque. Si l'utilisateur ferme le sélecteur → `AuthFailure(cancelled)`, et le contrôleur revient à `AsyncData` (pas de SnackBar) | ✅ `sign_in_with_google.dart`, `auth_repository_impl.dart:90-95`, `auth_controller.dart:63-65` | U |
| AUTH-10 | **Déconnexion** : déconnexion Google (si initialisé), puis Firebase. `authStateChanges` émet `null` | ✅ `auth_remote_data_source.dart:97-102` | U |
| AUTH-11 | Le profil `users/{uid}` est créé **à la première connexion seulement**. S'il existe, il n'est **jamais réécrit**, même avec une autre langue ou un autre thème | ✅ `auth_repository_impl.dart:65` | U |
| AUTH-12 | Contenu du profil créé : `displayName`, `language`, `themeMode` (nom de l'enum), `avatarUrl` seulement si la photo n'est pas null, `createdAt` = horodatage serveur. Aucune autre clé | ✅ `auth_repository_impl.dart:66-72`, `user_profile_dto.dart:20-27` | U |
| AUTH-13 | `displayName` du profil : nom Auth, sinon préfixe de l'email avant `@`, sinon `""`. **Tronqué à 50** caractères, sans trim. Vecteurs : `'x'*80`→50 car., `null` + `bob@example.com`→`'bob'`, 50 car.→inchangé | ✅ `auth_repository_impl.dart:76-80` | U |
| AUTH-14 | Traduction des erreurs Firebase : `invalid-credential`, `wrong-password`, `user-not-found`, `user-disabled` → `invalidCredentials`. `email-already-in-use` → `emailAlreadyInUse`. `weak-password` → `weakPassword`. `invalid-email` → `invalidEmail`. `too-many-requests` → `tooManyRequests`. `network-request-failed` → `network`. Tout autre code → `unknown` | ✅ `auth_repository_impl.dart:105-116` | U |
| AUTH-15 | Erreur Firestore pendant la création du profil : code `unavailable` → `NetworkFailure`, autre code → `UnknownFailure` | ✅ `auth_repository_impl.dart:96-100` | U |
| AUTH-16 | `AuthController` : `AsyncLoading` pendant l'action (boutons désactivés, spinner dans un `AnimatedSwitcher`), puis `AsyncError` avec une SnackBar traduite, ou `AsyncData` | ✅ `auth_controller.dart:59-66`, `auth_scaffold.dart:18-26`, `submit_button.dart` | W |
| AUTH-17 | **Persistance de session** : après redémarrage, un utilisateur déjà connecté arrive sur `/feed` sans ressaisir ses identifiants. Le jeton est rafraîchi par le SDK | 🟡 assuré par le SDK Firebase, `api_client_provider.dart:15`. Pas de test | W, I |
| AUTH-18 | Redirection : état auth en chargement sans valeur → `/splash`. On reste sur `/splash` si on y est déjà | ✅ `app_router.dart:23-25` | U |
| AUTH-19 | Déconnecté : toute route (`/feed`, `/map`, `/create`, `/profile`, `/settings`, `/splash`) → `/login`. `/login` et `/register` restent accessibles | ✅ `app_router.dart:31` | U |
| AUTH-20 | Connecté : `/login`, `/register` et `/splash` → `/feed`. Les autres routes ne bougent pas | ✅ `app_router.dart:32-33` | U |
| AUTH-21 | Flux auth en erreur (`AsyncError` sans valeur) : traité comme déconnecté → `/login` | ✅ par construction (`app_router.dart:27`). Pas de test | U |
| AUTH-22 | Toute requête API porte `Authorization: Bearer <idToken>` si un utilisateur est connecté, et aucun en-tête sinon | ✅ `api_client.dart:51-52` | U |

### 3.2 PROF : profil

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| PROF-01 | `users/{uid}` est lisible par tout utilisateur connecté (profil public) | ✅ `firestore.rules:33` | R |
| PROF-02 | Création et modification seulement par le propriétaire (`request.auth.uid == uid`) | ✅ `firestore.rules:34` | R |
| PROF-03 | ~~Clés autorisées **uniquement** : `displayName`, `bio`, `avatarUrl`, `language`, `themeMode`, `createdAt`. Toute autre clé (`handle`, `email`, `role`…) → refus~~ — remplacé par PROF-13 (en v2, le profil contient `role`, `status`, `handle` et des compteurs écrits par l'API) | ✅ v1 `firestore.rules:35` | R |
| PROF-04 | `displayName`, s'il est présent : chaîne de 50 caractères au plus (50 accepté, 51 refusé, nombre → refusé) | ✅ `firestore.rules:36-37` | R |
| PROF-05 | `bio`, si elle est présente : chaîne de 300 caractères au plus (300 accepté, 301 refusé) | ✅ `firestore.rules:38-39` | R |
| PROF-06 | Suppression interdite, même au propriétaire | ✅ `firestore.rules:40` | R |
| PROF-07 | Écran d'édition du profil : `displayName` (trimé, 1 à 50), `bio` (0 à 300, compteur visible), avatar, validation en temps réel. Les mêmes limites que les règles sont appliquées côté client | ⬜ proposition | U, W |
| PROF-08 | Avatar : la photo est envoyée par `POST /photos` (voir PHOTO-*), puis l'URL retournée est écrite dans `avatarUrl` | ⬜ | U |
| PROF-09 | Les règles valident `language ∈ {fr,en}`, `themeMode ∈ {system,light,dark}` et `avatarUrl is string` | ✅ `firestore.rules` (`validProfile`) | R |
| PROF-10 | `createdAt` ne peut plus être modifié après la création | ✅ `firestore.rules` (update sans `createdAt`) | R |
| PROF-11 | ~~Tableau de bord : « Mes spots » (`authorId == uid`, tri `createdAt` décroissant) et « Favoris » (voir FAV-*)~~ — remplacé par PROF-15 | ⬜ (sujet §2.1) | U, W |
| PROF-12 | ~~L'écran profil affiche l'avatar (`CachedNetworkImageProvider`) ou une icône par défaut, le nom, l'email, un bouton Paramètres et un bouton Déconnexion~~ — remplacé par PROF-15 (écran actuel, v1) | 🟡 `profile_screen.dart:18-77` (marqué TODO) | W |
| PROF-13 | **Règles v2 du profil** : le propriétaire peut créer son profil avec les clés de PROF-03, puis ne modifier que `displayName`, `bio`, `avatarUrl`, `language`, `themeMode` (contrôle par `request.resource.data.diff(resource.data).affectedKeys().hasOnly([...])`, et non plus par les clés du document résultant, qui contiendra `role`, `status`…). `role`, `status`, `handle`, `suspendedAt`, `suspendedReason` et les compteurs sont refusés au client | ✅ `firestore.rules` (`affectedKeys().hasOnly`) | R |
| PROF-14 | **Pseudo** (`handle`) : `PUT /me/handle` ; trimé, minuscules, `^[a-z0-9._]{3,30}$` (422 sinon), unique (409 si pris), réservé dans `handles/{handle}` dans la même transaction, l'ancien est libéré. Vecteurs : `"Lea.Explore"` → `lea.explore` ; `"ab"` → 422 ; `"elias"` déjà pris → 409 | ✅ `routes/me.py`, `user_repository.change_handle` | A |
| PROF-15 | **Écran profil v2** (ouvert depuis l'avatar de la barre du haut) : avatar, stats (posts / spots créés / abonnés / abonnements), bio, « Modifier le profil », roue dentée → Paramètres ; onglets **Posts** (grille, POST-20), **Spots créés** (`authorId == uid`, `createdAt` décroissant), **Signets** (FAV-08) | ⬜ (`BRIEF.md` parcours 9) | U, W |
| PROF-16 | Profil d'un autre utilisateur : mêmes stats et onglets Posts et Spots créés, boutons **S'abonner** (FOLLOW-04) et **Message** (MSG-12). L'onglet Signets n'est visible que sur son propre profil | ⬜ | W |
| PROF-17 | Compteurs du profil écrits par l'API : `postCount` (posts visibles), `spotCount` (spots créés), `followerCount`, `followingCount`, tous ≥ 0 | ✅ `user_repository.refresh_counters` | A |

### 3.3 SPOT : création, suppression, édition

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| SPOT-01 | `POST /spots` exige un jeton valide. Jeton invalide → 401 `"Jeton invalide ou expiré"` (en-tête absent : voir API-10) | ✅ `routes/spots.py:17-18`, `auth.py:26-29` | A |
| SPOT-02 | `id` : UUID optionnel fourni par l'app. Non-UUID (`"abc"`) → 422. Absent → uuid4 généré par le serveur. La réponse renvoie l'id canonique en minuscules (`"6F9…"` → `"6f9…"`) | ✅ `spot.py:30`, `spots.py:24` | A |
| SPOT-03 | `title` trimé, **3 à 80** caractères. Vecteurs : `"ab"`→422, `"  ab  "`→422, `"abc"`→201, `"  abc  "`→201 et stocké `"abc"`, 80 car.→201, 81 car.→422, absent→422 | ✅ `spot.py:27,31` | A, U |
| SPOT-04 | `description` trimée, 2000 caractères au plus. Absente → `""`. 2001 car. → 422 | ✅ `spot.py:32` | A, U |
| SPOT-05 | `category` dans l'enum (6 valeurs). `"Cafe"`, `"bar"` ou absente → 422 | ✅ `spot.py:11-17,33` | A, U |
| SPOT-06 | `address` trimée, 200 caractères au plus. Absente → `""` | ✅ `spot.py:34` | A, U |
| SPOT-07 | `location` obligatoire. Bornes incluses : `lat` −90..90 et `lng` −180..180. Vecteurs : `{90,180}`→OK, `{-90,-180}`→OK, `{90.0001,0}`→422, `{0,-180.01}`→422, `location` absente→422 | ✅ `spot.py:20-22,35` | A, U |
| SPOT-08 | `tags` : chaque tag est trimé et mis en minuscules, les vides et les **doublons** sont retirés, **puis** la limite de 10 est vérifiée. Vecteurs : `["  Rooftop ","","SUNSET","rooftop"]` → `["rooftop","sunset"]` ; 11 tags distincts → 422 ; 10 tags distincts + 1 vide → 201 ; 11 tags dont 2 identiques → 201 (10 gardés) | ✅ `spot.py:36,41-47` (corrigé depuis le 2026-12-10) | A, U |
| SPOT-09 | ~~`photoUrls` : 1 à 6 éléments (0 → 422, 7 → 422). Chaque URL doit commencer par `PUBLIC_URL/uploads/` (sinon 422 « les photos doivent d'abord être envoyées via POST /photos ») et appartenir à l'auteur (sinon **403** « Vous ne pouvez utiliser que vos propres photos »)~~ — remplacé par POST-03 (en v2, un spot ne porte plus de média) | ✅ v1 `spot.py:37,49-54`, `spots.py:19-20`, `storage.py:40-45` | A, U |
| SPOT-10 | Le corps JSON est en camelCase (`photoUrls`). La forme snake_case (`photo_urls`) est aussi acceptée | ✅ `spot.py:27` | A |
| SPOT-11 | ~~Document écrit : champs validés, plus `authorId = uid`, `authorName` (voir §2.4), `ratingCount = ratingSum = ratingAverage = commentCount = 0` et `createdAt` = horodatage serveur. L'`id` n'est **pas** stocké comme champ~~ — remplacé par SPOT-20 | ✅ v1 `spot.py:56-66`, `spot_repository.py:22` | A, U |
| SPOT-12 | **Création idempotente** : premier envoi → **201** `{"id"}`. Renvoi du même `id` → **200** `{"id"}`, sans doublon et sans réécriture (même si le corps diffère) | ✅ `spots.py:21-24`, `spot_repository.py:19-25` | A |
| SPOT-13 | ~~`DELETE /spots/{id}` : spot inexistant → **404** `"Spot introuvable"`. Utilisateur différent de l'auteur → **403** `"Seul l'auteur peut supprimer ce spot"`. Auteur → **204** sans corps. Le contrôle 404 passe avant le contrôle 403~~ — remplacé par SPOT-22 | ✅ v1 `spots.py:27-35` | A |
| SPOT-14 | ~~**Suppression en cascade** : le document, ses `comments/*` et ses `ratings/*` sont supprimés (suppression récursive), puis les fichiers photo hébergés chez nous~~ — remplacé par SPOT-23 | ✅ v1 `spot_repository.py:28-30`, `spots.py:34-35`, `storage.py:48-51` | A |
| SPOT-15 | Après suppression, les favoris `users/*/favorites/{id}` qui pointent vers ce spot sont ignorés à l'affichage (filet de sécurité en plus du nettoyage SPOT-23) | ⬜ proposition (voir ⚠️ E8) | U |
| SPOT-16 | ~~**Édition** : `PATCH /spots/{id}`, auteur seulement~~ — remplacé par SPOT-21 (auteur **ou modérateur** ; les autres passent par une proposition, MOD-01) | ⬜ | A |
| SPOT-17 | Sous-formulaire « Créer un nouveau spot » du parcours de création de post (POST-17) : validation en temps réel avec **les mêmes bornes** que le serveur (SPOT-03 à SPOT-08, sans média), dans un validateur de domaine en Dart pur (`SpotValidators`). Publier reste désactivé tant que le sous-formulaire est invalide | ⬜ | U, W |
| SPOT-18 | Le parcours de création génère les UUID **une seule fois**, à l'ouverture : celui du post et, si besoin, celui du nouveau spot. Ils sont réutilisés pour tous les envois (voir OFF-04) | ⬜ (paquet `uuid` présent dans `pubspec.yaml`) | U |
| SPOT-19 | La lecture des spots se fait directement dans Firestore (temps réel et cache), jamais par l'API | ✅ architecture (`routes/spots.py:1-4`) | U |
| SPOT-20 | **Document v2** : champs validés (SPOT-03 à SPOT-08), `authorId`, `authorName`, `ratingCount = ratingSum = ratingAverage = 0`, `ratingHistogram` à zéro, `postCount = 0`, `coverUrl = coverPostId = null`, `status = "active"`, `createdAt` et `updatedAt` = horodatage serveur. Plus de `photoUrls` ni de `commentCount`. `POST /spots` refuse le champ `photoUrls` (422) | ✅ `entities/spot.py` (`extra=forbid`) | A, U |
| SPOT-21 | **Modification directe** : `PATCH /spots/{id}` avec un sous-ensemble de `title`, `description`, `category`, `address`, `location`, `tags` (autre champ → 422), mêmes contraintes que SPOT-03 à SPOT-08. Autorisé si `canEditSpot` (ROLE-03), sinon **403** avec `code = "not_owner"` (l'app propose alors « Proposer une modification »). 404 si absent, 409 si fusionné. Met `updatedAt` à jour. Un modérateur qui modifie le spot d'un autre → journal `edit_spot` | ✅ `routes/spots.py:update_spot` | A |
| SPOT-22 | **Suppression v2** : `DELETE /spots/{id}`, 404 si absent. Un modérateur peut toujours supprimer (journal `delete_spot`). Le créateur ne peut supprimer que si aucun post **d'un autre utilisateur** n'est rattaché au spot, sinon **409** `"Ce spot contient des posts d'autres utilisateurs"`. Tout autre utilisateur → 403. Réponse **204** | ✅ `routes/spots.py:delete_spot` | A |
| SPOT-23 | **Cascade v2** : suppression des `ratings/*`, de tous les posts du spot (avec leurs likes, commentaires et fichiers, comme POST-07), des favoris qui pointent vers le spot (`collectionGroup('favorites').where('spotId')`), et fermeture de ses propositions en attente (MOD-07) | ✅ `spot_repository.delete` | A, I |
| SPOT-24 | **Anti-doublon à 50 m** : à la création d'un spot, l'app cherche les spots `active` à une distance **≤ 50 m** (borne incluse, `nearbyDuplicates`, `data.js:215-216`). S'il y en a, elle affiche « Ce spot existe peut-être déjà » avec, pour chacun, le nom, la distance et « Utiliser ce spot ». L'utilisateur peut quand même créer son spot : l'avertissement **ne bloque pas**. Le serveur ne bloque pas non plus, pour ne pas casser la synchronisation hors-ligne ; les doublons sont fusionnés ensuite par un modérateur (MOD-15). Vecteurs en §5.4 | ⬜ | U, W |
| SPOT-25 | **Couverture** = premier média du post **visible le plus aimé** du spot (le `posterUrl` si ce média est une vidéo). À égalité de `likeCount`, le post le plus récent. Aucun post visible → `coverUrl = null` et l'app affiche une image par défaut selon la catégorie. L'API recalcule `coverUrl` et `coverPostId` (requête `where spotId, where hidden == false, orderBy likeCount desc, createdAt desc, limit 1`) après un J'aime ou son retrait, une création, un masquage, un réaffichage ou une suppression de post, et une fusion | 🟡 API ✅ `spot_repository.refresh_posts` (recalcul complet après chaque écriture) ; app ⬜ | A, U |
| SPOT-26 | `postCount` = nombre de posts **visibles** du spot, tenu à jour dans la même transaction que l'écriture du post (création, suppression, masquage, réaffichage, fusion). Vecteurs `data.js` : s1 = 2, s2 = **1** (p17 masqué), s3 = 2, s4 = 2, s6 = 2, les autres = 1 | 🟡 API ✅ `spot_repository.refresh_posts` ; app ⬜ | A, U |
| SPOT-27 | Un spot `merged` n'apparaît ni dans le flux, ni sur la carte, ni dans la recherche, ni dans les suggestions. Ouvrir `/spot/<id>` d'un spot fusionné redirige vers `/spot/<mergedInto>` | ⬜ proposition | U, W |
| SPOT-28 | Utilisateur suspendu → **403** sur `POST /spots` et `PATCH /spots/{id}` (ROLE-05) | ✅ `auth.ActiveUser` | A |

### 3.4 NOTE : notation

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| NOTE-01 | `PUT /spots/{id}/rating` avec le corps `{"value": n}`, où `n` est un **entier de 1 à 5**. Vecteurs : 1→200, 5→200, 0→422, 6→422, 3.5→422, absent→422. La note reste sur le **spot** en v2 | ✅ `entities/rating.py:6`, `spots.py:38-43` | A |
| NOTE-02 | Spot inexistant → **404**, et rien n'est écrit | ✅ `spot_repository.py:42-43`, `spots.py:41-42` | A |
| NOTE-03 | **Une note par utilisateur et par spot** : le document `ratings/{uid}` est unique | ✅ `spot_repository.py:37` | A |
| NOTE-04 | Première note d'un utilisateur : `ratingCount + 1` et `ratingSum + value` | ✅ `spot_repository.py:47-48` | A, U |
| NOTE-05 | Nouvelle note du même utilisateur : `ratingCount` **inchangé** et `ratingSum` devient `ratingSum − ancienne + nouvelle`. Renvoyer la même valeur ne change rien | ✅ `spot_repository.py:44-48` | A, U |
| NOTE-06 | `ratingAverage = round(ratingSum / ratingCount, 1)` avec le `round` de Python (arrondi au pair le plus proche sur le flottant, voir ⚠️ E6). Réponse 200 : `{"ratingCount", "ratingAverage"}` | ✅ `spot_repository.py:49,53`, `rating.py:9-12` | A, U |
| NOTE-07 | Lecture et écriture dans **une transaction Firestore** : deux notes simultanées ne faussent ni le compteur ni la somme | ✅ `spot_repository.py:39-55` | I (émulateur) |
| NOTE-08 | Document de note : `{value, updatedAt: horodatage serveur}` | ✅ `spot_repository.py:51` | A |
| NOTE-09 | L'auteur peut noter son propre spot (aucune restriction) | ✅ tel qu'implémenté (voir §8) | A |
| NOTE-10 | ~~Notation directement depuis la carte du flux et depuis la fiche~~ — remplacé par NOTE-11 (le flux affiche des posts, la note porte sur leur spot) | ⬜ | W |
| NOTE-11 | Notation du **spot** depuis la page Spot (« Votre note ») et depuis un post du flux (**proposition** : étoiles dans la feuille ouverte par le nom du spot, pour respecter le sujet §2.2, voir ⚠️ E27). La note de l'utilisateur (`ratings/{uid}`) est affichée en premier. Seul le widget de note est reconstruit | ⬜ | W |
| NOTE-12 | **Répartition** des notes sur la page Spot (barres 5 à 1) à partir de `ratingHistogram`, tenu à jour dans la même transaction que NOTE-04 et NOTE-05 (ancienne valeur − 1, nouvelle + 1). La somme des barres vaut `ratingCount` | 🟡 API ✅ `spot_repository.rate` ; app ⬜ | A, W |
| NOTE-13 | Une note crée ou met à jour une notification `rating` pour le créateur du spot (NOTIF-04), sauf s'il note son propre spot | ✅ `routes/spots.py:rate_spot` | A |
| NOTE-14 | Utilisateur suspendu → 403 (proposition, ROLE-05) | ✅ `auth.ActiveUser` | A |

**Vecteurs de test NOTE-04 à NOTE-06** (un seul spot, enchaînés dans l'ordre) :

| # | Action | ratingCount | ratingSum | ratingAverage attendu |
|---|---|---|---|---|
| 0 | Spot créé | 0 | 0 | 0 |
| 1 | A note 4 | 1 | 4 | **4.0** |
| 2 | B note 5 | 2 | 9 | **4.5** |
| 3 | A change pour 2 | 2 | 7 | **3.5** |
| 4 | A renvoie 2 | 2 | 7 | **3.5** |
| 5 | C note 5 | 3 | 12 | **4.0** |
| 6 | D note 5 | 4 | 17 | **4.2** (17/4 = 4.25, arrondi au pair) |
| 7 | C change pour 1 | 4 | 13 | **3.2** (13/4 = 3.25, arrondi au pair) |
| 8 | E note 0 | 4 | 13 | 3.2, réponse 422, rien n'a changé |

Vecteurs isolés : notes {4,5,5} → 4.7, {4,4,3} → 3.7, {4,4,5} → 4.3, {5,5,5,5,1} → 4.2, {1,1,1,2} → 1.2 (5/4 = 1.25).

### 3.5 COM : commentaires

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| COM-01 | ~~`POST /spots/{id}/comments` avec `{"text"}` : texte trimé, **1 à 500** caractères. Vecteurs : `"   "`→422, `""`→422, `" ok "`→201 et stocké `"ok"`, 500 car.→201, 501 car.→422. Réponse **201** `{"id"}`~~ — remplacé par COM-08 | ✅ v1 `entities/comment.py:6-8`, `routes/comments.py:11-16` | A |
| COM-02 | ~~Spot inexistant → **404** `"Spot introuvable"`~~ — remplacé par COM-09 | ✅ v1 `comments.py:13-14` | A |
| COM-03 | ~~Document : `text`, `authorId`, `authorName`, `authorAvatarUrl`, `createdAt`~~ — remplacé par COM-10 | ✅ v1 `comment.py:10-16`, `comment_repository.py:23` | A |
| COM-04 | ~~Création : `commentCount + 1` du spot dans le même lot~~ — remplacé par COM-10 | ✅ v1 `comment_repository.py:18-26` | A, I |
| COM-05 | ~~`DELETE /spots/{id}/comments/{cid}` : 404 `"Commentaire introuvable"`, 403 `"Seul l'auteur peut supprimer ce commentaire"` pour tout autre utilisateur, 204 et `commentCount − 1` pour l'auteur~~ — remplacé par COM-11 | ✅ v1 `comments.py:19-26`, `comment_repository.py:29-35` | A |
| COM-06 | Affichage des commentaires d'un **post** par `createdAt` **croissant** (le plus ancien en premier, comme la maquette), avec l'heure relative (« il y a 3 h » / « 3 h ago ») | ⬜ proposition (`core.js:103-109`) | U, W |
| COM-07 | Envoi d'un commentaire depuis l'Accueil, l'Immersif ou la page Post : le champ est vidé après un 201, le bouton est désactivé si le texte trimé est vide ou dépasse 500 caractères, et la page n'est pas reconstruite | ⬜ | W |
| COM-08 | `POST /posts/{id}/comments` avec `{"text"}` : mêmes contraintes et vecteurs que COM-01 (1 à 500 caractères trimés). Réponse **201** `{"id"}` | ✅ `routes/post_comments.py` | A |
| COM-09 | Post inexistant, ou masqué pour un non-modérateur → **404** `"Post introuvable"` ; rien n'est écrit | ✅ `routes/posts.py:find_visible_post` | A |
| COM-10 | Document `posts/{id}/comments/{cid}` : comme COM-03, plus `mentions`. `commentCount + 1` **du post** dans le même lot | ✅ `comment_repository.create_on_post` | A, I |
| COM-11 | `DELETE /posts/{pid}/comments/{cid}` : 404 si absent. Autorisé pour l'auteur du commentaire, l'**auteur du post** (proposition, §8.2) ou un modérateur (journal `delete_comment`) ; 403 sinon. **204** et `commentCount − 1` du post dans le même lot | ✅ `routes/post_comments.py:delete_comment` | A |
| COM-12 | Un commentaire crée une notification `comment` pour l'auteur du post, et une notification `mention` pour chaque `@pseudo` reconnu (comme POST-13) | ✅ `routes/post_comments.py` | A |
| COM-13 | Utilisateur suspendu → **403** (ROLE-05) | ✅ `auth.ActiveUser` | A |

### 3.6 FAV : favoris

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| FAV-01 | Un favori est le document `users/{uid}/favorites/{spotId}` (ID = id du spot), écrit **directement par le client**, sans passer par l'API | 🟡 règles ✅ `firestore.rules:42-44`, app ⬜ | R, U |
| FAV-02 | Seul le propriétaire peut lire ou écrire ses favoris. Un autre utilisateur connecté ou un visiteur non connecté est refusé, y compris pour lister la collection | ✅ `firestore.rules:43` | R |
| FAV-03 | **Bascule** : si le favori est absent, `toggle` crée `{createdAt: serverTimestamp()}`. S'il est présent, `toggle` le supprime. Deux `add` donnent un seul document, et un `remove` sur un favori absent ne lève pas d'erreur | ⬜ proposition | U |
| FAV-04 | La bascule met à jour l'interface immédiatement (optimiste) et fonctionne hors-ligne (file d'écriture du SDK Firestore) | ⬜ | U, W |
| FAV-05 | Seul le bouton favori est reconstruit (voir FEED-04) | ⬜ | W |
| FAV-06 | La liste « Favoris » du profil est triée par `createdAt` décroissant, et les favoris orphelins sont ignorés (voir SPOT-15) | ⬜ proposition | U |
| FAV-07 | **Signet de spot** (v2) : l'icône signet de l'Accueil, de l'Immersif et de la page Spot enregistre le **spot** du post, pas le post. Elle est allumée sur tous les posts de ce spot. Ce n'est pas un J'aime (POST-09) | ⬜ (`data.js:8`) | U, W |
| FAV-08 | Onglet **Signets** du profil = la liste FAV-06. Vecteur `data.js` : s3, s4, s11 | ⬜ | U, W |
| FAV-09 | Document v2 : `{spotId, createdAt}` (le champ `spotId` sert à la fusion et à la suppression, §2.6). Lors d'une fusion, chaque favori de la source devient un favori de la cible, sans doublon si l'utilisateur avait déjà la cible | 🟡 API ✅ `spot_repository.merge`, règles ✅ ; app ⬜ | U, A |

### 3.7 PHOTO : photos

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| PHOTO-01 | `POST /photos` en multipart avec le champ **`file`**, jeton obligatoire. Réponse **201** `{"url"}`. Champ manquant → 422 | ✅ `routes/photos.py:10-12` | A |
| PHOTO-02 | Le format est détecté par les **octets magiques**, pas par le nom ni le Content-Type. JPEG `FF D8 FF` → `.jpg`. PNG `89 50 4E 47` → `.png`. WebP `RIFF????WEBP` → `.webp`. Tout autre contenu (GIF, PDF, texte, fichier vide) → **415**, quel que soit le nom du fichier `"Format accepté : JPEG, PNG ou WebP"`. Vecteur : un PNG nommé `x.jpg` → URL en `.png` | ✅ `storage.py:11-19,31-33` | A, U |
| PHOTO-03 | Taille maximale **5 Mio = 5 242 880 octets**, borne incluse. 5 242 880 octets → 201, 5 242 881 → **413** `"Photo trop lourde (5 Mo maximum)"`. En production, nginx coupe à 6 Mo (`client_max_body_size 6M`) | ✅ `storage.py:8,28-30` | A |
| PHOTO-04 | La taille est contrôlée **avant** le format : un fichier texte de 6 Mo → 413, pas 415 | ✅ `storage.py:28-33` | A |
| PHOTO-05 | Nom de fichier `<uid>_<uuid4><ext>` (uid de l'auteur en préfixe). URL `PUBLIC_URL/uploads/<uid>_<uuid4>.<ext>`. Le même fichier envoyé deux fois donne deux URLs différentes | ✅ `storage.py:35-37` | A |
| PHOTO-06 | Les photos sont servies en statique sous `/uploads/<nom>`, **sans** jeton. Fichier inconnu → 404 | ✅ `main.py:23` | A |
| PHOTO-07 | ~~Les fichiers sont supprimés avec le spot (voir SPOT-14). Seules les URLs de notre hôte sont concernées~~ — remplacé par MEDIA-11 (les fichiers appartiennent au post) | ✅ v1 `storage.py:48-51` | A |
| PHOTO-08 | ~~Côté app : photo prise avec l'appareil ou choisie dans la galerie, avec aperçu, annotation au doigt, puis compression sous 5 Mo~~ — remplacé par MEDIA-08 (annotation des photos seulement, vidéos non annotées) | ⬜ (sujet §2.4) | W, U |
| PHOTO-09 | Toutes les images distantes passent par `CachedNetworkImage` (ou son provider), avec un placeholder et un widget d'erreur | 🟡 seulement l'avatar (`profile_screen.dart:68`) | W |
| PHOTO-10 | Côté app, 413 → message « Photo trop lourde » et 415 → message « Format non supporté » | ⬜ proposition (voir ⚠️ E3) | U |

### 3.8 GEO : géolocalisation, carte, géocodage

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| GEO-01 | Distance calculée par **Haversine** avec R = 6371 km, comme `SpotShare.distanceKm` de la maquette. Voir les vecteurs ci-dessous (écart toléré ±0,005 km) | ⬜ côté app (référence `data.js:203-208`) | U |
| GEO-02 | `distance(a, a) = 0` et `distance(a, b) = distance(b, a)` | ⬜ | U |
| GEO-03 | Filtre par rayon **inclusif** : un spot est gardé si `distance ≤ rayon`. Un spot situé exactement à la distance du rayon est inclus | ⬜ proposition | U |
| GEO-04 | Liste « à proximité » triée par distance **croissante**. À distance égale, tri par `createdAt` décroissant | ⬜ proposition | U |
| GEO-05 | Distance affichée « à {d} km » / « {d} km away », avec 1 décimale et le séparateur décimal de la langue (`1,2` en FR, `1.2` en EN) | ⬜ proposition (`core.js:54,72`) | U, W |
| GEO-06 | **Clustering** : les marqueurs proches à un zoom donné sont regroupés. Le cluster affiche le nombre de spots, et la somme des clusters et des marqueurs isolés est égale au nombre de spots filtrés. Un tap sur un cluster zoome dessus | ⬜ (sujet §2.2 et grille §4) | W |
| GEO-07 | Fond de carte OpenStreetMap via `flutter_map`, sans clé | ⬜ (`CLAUDE.md`) | W |
| GEO-08 | Permission GPS refusée ou GPS indisponible : pas de crash, un message s'affiche et la recherche d'adresse reste possible | ⬜ proposition | W |
| GEO-09 | `GET /geocode/search?q=&lang=` : jeton obligatoire. `q` de **3 à 200** caractères (non trimé : 2 car. → 422, 201 car. → 422). `lang ∈ {fr,en}` avec `fr` par défaut, et `de` → 422. Au plus 5 résultats. Réponse 200 `[Place]` | ✅ `routes/geocode.py:33-40` | A |
| GEO-10 | `GET /geocode/reverse?lat=&lng=&lang=` : jeton obligatoire. `lat` de −90 à 90 et `lng` de −180 à 180, bornes incluses (91 → 422). Réponse 200 avec la première `Place`, ou `null` si aucun résultat | ✅ `geocode.py:43-52` | A |
| GEO-11 | Fournisseur en échec (erreur HTTP, statut non 2xx, timeout de 10 s, erreur réseau) → **502** `"Service de géocodage indisponible"` | ✅ `geocode.py:21-29` | A |
| GEO-12 | **La clé Geoapify n'est jamais exposée** : elle n'apparaît dans aucune réponse ni dans le code de l'app, et l'app appelle seulement `/geocode/*`. Test : le corps des réponses (y compris les 502) ne contient pas la clé, et `grep -ri geoapify app/lib` ne renvoie rien | ✅ `geocode.py:24`, `config.py:10` | A |
| GEO-13 | Correspondance des champs : `formatted` → `label`, `lat` → `lat`, `lon` → `lng` | ✅ `geocode.py:30` | A |
| GEO-14 | **Repère de carte** (« signet » de carte, v2) : un appui long (mobile), un clic droit (web) ou le bouton « Poser un signet » pose un repère aux coordonnées choisies. Un seul repère à la fois : en poser un autre remplace le premier | ⬜ (`BRIEF.md` parcours 5) | W |
| GEO-15 | **Rayon** réglable par un curseur de **100 m à 10 km**, bornes incluses ; une valeur hors bornes est ramenée à la borne. Le cercle est dessiné sur la carte. **Proposition** : 1 km par défaut, pas de 100 m jusqu'à 1 km puis de 500 m | ⬜ | U, W |
| GEO-16 | **Résultats du repère** : spots `active` avec `distance(repère, spot) ≤ rayon` (inclusif, GEO-03), triés par distance croissante (GEO-04), filtres de catégorie appliqués ; sous chaque spot, ses posts **visibles** (`createdAt` décroissant). Même calcul que `spotsAround` (`data.js:210-213`). Vecteurs en §5.4 | ⬜ | U |
| GEO-17 | Bouton « Autour de moi » : le repère revient sur la position GPS de l'utilisateur ; sans permission → GEO-08 | ⬜ | W |
| GEO-18 | Marqueur d'un spot = vignette de sa **couverture** (SPOT-25), regroupé en bulles (GEO-06). Un tap ouvre l'aperçu, puis la page Spot | ⬜ | W |
| GEO-19 | Le filtrage par rayon se fait côté client sur les spots chargés (Firestore n'a pas de requête géographique). **Proposition** pour passer à l'échelle : champ `geohash` écrit par l'API et requêtes par préfixe (§8.2) | ⬜ proposition | U |

**Vecteurs Haversine.** Calculés avec R = 6371 km depuis `USER_POSITION` (République, 48.8674, 2.3636, `data.js:53`) vers les 12 spots de `data.js` (v2), arrondis à 2 décimales :

| Destination (`data.js`) | Coordonnées | Distance (km) | Rang (tri GEO-04) |
|---|---|---|---|
| s10 Place de la République | 48.8676, 2.3631 | **0.04** | 1 |
| s6 Canal Saint-Martin | 48.8710, 2.3650 | **0.41** | 2 |
| s12 Marché des Enfants Rouges | 48.8627, 2.3619 | **0.54** | 3 |
| s7 Ten Belles | 48.8722, 2.3654 | **0.55** | 4 |
| s2 Café Loustic | 48.8640, 2.3570 | **0.61** | 5 |
| s3 Rue Dénoyez | 48.8722, 2.3770 | **1.12** | 6 |
| s1 Rooftop du Perchoir | 48.8656, 2.3803 | **1.24** | 7 |
| s4 Parc des Buttes-Chaumont | 48.8809, 2.3828 | **2.06** | 8 |
| s8 Sacré-Cœur, marches ouest | 48.8867, 2.3431 | **2.62** | 9 |
| s5 Le Train Bleu | 48.8443, 2.3740 | **2.68** | 10 |
| s9 Jardin du Luxembourg | 48.8462, 2.3372 | **3.05** | 11 |
| s11 Pont Alexandre III | 48.8639, 2.3136 | **3.68** | 12 |

Autres vecteurs : s1 Perchoir → s4 Buttes-Chaumont = **1.71**. s6 → s7 = **0.137** (136,6 m : pas un doublon). s10 → s6 = **0.403**. (0,0) → (0,1) = **111.19**. (0,0) → (0,180) = **20015.09**. Paris (48.8566, 2.3522) → Lyon (45.7640, 4.8357) = **391.50**. Même point = **0**.

**Vecteurs de rayon (GEO-03)** depuis République :

| Rayon | Spots gardés |
|---|---|
| 1 km | s10, s6, s12, s7, s2 (5) |
| 2 km | les 5 précédents, plus s3 et s1 (7) |
| 3 km | les 7 précédents, plus s4, s8 et s5 (10). s9 (3.0475) est exclu |
| 3.05 km | 11 (s9 inclus, 3.0475 ≤ 3.05) ; s11 (3.678) exclu |
| 4 km | les 12 |

### 3.9 FEED : flux immersif

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| FEED-01 | ~~Requête `spots` triée par `createdAt` décroissant~~ — remplacé par FEED-08 (le flux montre des posts) | ⬜ | U |
| FEED-02 | ~~Mode immersif vertical : un spot par page~~ — remplacé par FEED-09 | ⬜ (sujet §2.2) | W |
| FEED-03 | ~~Chaque carte affiche la photo, le titre, la catégorie, la note…~~ — remplacé par FEED-10 | ⬜ proposition (maquettes) | W |
| FEED-04 | **Rebuild chirurgical** : aimer un post, basculer le signet du spot, noter ou commenter ne reconstruit **ni la page ni la carte du post**, seulement le widget concerné. Test : compteurs de `build` (widgets sondes) sur la page, la carte et le bouton. Après un tap sur J'aime, compteur page +0, compteur carte +0 et compteur bouton +1 | ⬜ (sujet §3.2, grille §1) | W |
| FEED-05 | Les états asynchrones sont explicites : chargement → indicateur, erreur → message traduit et bouton Réessayer, liste vide → état vide, données → liste ou `PageView`. Utiliser `AsyncValue.when` ou un `switch` exhaustif | ⬜ | W |
| FEED-06 | Transition **Hero** du premier média vers la page Post (tag `post-media-<postId>`), et de la couverture vers la page Spot depuis la carte (tag `spot-cover-<spotId>`) | ⬜ (sujet §3.4) | W |
| FEED-07 | Pagination par lots de 20 (`limit` et `startAfter`) | ⬜ proposition | U |
| FEED-08 | Requête `posts` `where hidden == false`, triée par `createdAt` **décroissant**. Vecteur `data.js` : p11, p12, p13 (le 2026-12-10), puis p1, p14, p2, p3, p15, p4, p5, p6, p16, p7, p8, p9, p10 ; p17 (masqué) n'apparaît pas | ⬜ | U |
| FEED-09 | **Immersif** (onglet central) : `PageView` vertical plein écran, **un post par page**, swipe horizontal entre ses médias, vidéos en lecture automatique (MEDIA-09). Actions à droite : J'aime, commentaires, partage, signet du spot, avatar de l'auteur. En bas : nom du spot (cliquable → page Spot) et légende | ⬜ (`BRIEF.md` parcours 2) | W |
| FEED-10 | **Accueil** : carte de post avec en-tête auteur + **nom du spot cliquable** + distance (GEO-05) ; carrousel de médias avec indicateur de position ; actions J'aime, commenter, partager (SHARE-06, SHARE-07), signet du spot (FAV-07) ; `likeCount`, `commentCount`, légende, heure relative | ⬜ (`BRIEF.md` parcours 1) | W |
| FEED-11 | **Double-tap** sur un média : aime le post (jamais de retrait) avec une animation de cœur ; s'il est déjà aimé, l'animation joue sans nouvel appel. Le bouton ♥ bascule J'aime / retrait | ⬜ | W |
| FEED-12 | Les posts des spots fusionnés restent affichés avec le nom du spot conservé (leur `spotId` a changé, MOD-15) | ⬜ | U |

### 3.10 DET : fiche détaillée

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| DET-01 | La page Spot affiche en en-tête la couverture, le titre, la description complète, la catégorie, l'adresse, la distance, la note moyenne, le nombre d'avis et la répartition (NOTE-12), la note de l'utilisateur, les tags (`#tag`), le signet, Partager, Itinéraire et une mini-carte | ⬜ (sujet §2.3, `BRIEF.md` parcours 3) | W |
| DET-02 | ~~Galerie : carrousel des photos du spot~~ — remplacé par DET-05 et DET-09 (les médias appartiennent aux posts) | ⬜ | W |
| DET-03 | ~~Bouton Supprimer visible seulement si `authorId == uid`~~ — remplacé par DET-06 | ⬜ | W |
| DET-04 | Spot inexistant ou supprimé (document absent) → écran « Spot introuvable ». Spot fusionné → redirection (SPOT-27) | ⬜ proposition | W |
| DET-05 | **Grille de tous les posts visibles du spot** (`createdAt` décroissant), vignette = premier média (poster pour une vidéo) avec un badge ▶ si le post contient une vidéo ; bouton « Publier ici » (POST-18) ; grille vide → état vide avec « Publier ici » | ⬜ | W |
| DET-06 | Boutons selon les droits : « **Modifier** » si `canEditSpot` (ROLE-03), sinon « **Proposer une modification** » (MOD-01) ; « Signaler » pour tous (MOD-08) ; « Supprimer » pour le créateur ou un modérateur, avec confirmation (SPOT-22). Un 403, 404 ou 409 affiche le message traduit | ⬜ | W |
| DET-07 | Formulaire « Proposer une modification » : champs préremplis, diff visible avant envoi, raison facultative (≤ 500), envoi désactivé si rien n'a changé | ⬜ | W |
| DET-08 | « Itinéraire » ouvre l'application de cartes du téléphone sur les coordonnées du spot | ⬜ proposition | W |
| DET-09 | **Page Post** (`/post/<id>`) : carrousel de médias à swipe avec indicateur, tap → plein écran avec zoom (`InteractiveViewer`) pour les images (exigence de galerie du sujet §2.3), légende, commentaires, J'aime, signet du spot, partage, « Signaler ». Post masqué ou supprimé → « Publication indisponible » | ⬜ | W |

### 3.11 OFF : hors-ligne et synchronisation

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| OFF-01 | Le cache Firestore est activé (`persistenceEnabled: true`) avant tout appel Firestore. Hors-ligne, les spots déjà lus restent affichés | ✅ `main.dart:21-23` | I |
| OFF-02 | Les images déjà vues restent affichées hors-ligne (cache disque de `CachedNetworkImage`) | 🟡 dépend de PHOTO-09 | I |
| OFF-03 | ~~Création hors-ligne : le spot (champs, UUID, chemins locaux des photos) est mis en file~~ — remplacé par OFF-14 | ⬜ proposition (base locale à choisir) | U |
| OFF-04 | Les UUID (post et, s'il y a lieu, nouveau spot) sont fixés à la création du brouillon et ne changent jamais lors des tentatives suivantes | ⬜ | U |
| OFF-05 | ~~Ordre de synchronisation : photos, puis `POST /spots`~~ — remplacé par OFF-15 | ⬜ | U |
| OFF-06 | ~~Les réponses 201 et 200 de `POST /spots` sont des succès~~ — remplacé par OFF-16 | ⬜ | U |
| OFF-07 | Synchronisation automatique au retour du réseau (écoute de la connectivité) et au démarrage de l'app, sans action de l'utilisateur | ⬜ (sujet §2.6) | U, I |
| OFF-08 | Retries idempotents : si la réponse 201 a été perdue, le renvoi donne 200 et aucun doublon (voir SPOT-12) | 🟡 serveur ✅, client ⬜ | A, U |
| OFF-09 | Erreurs : `NetworkFailure` ou 5xx → l'élément reste `pending` et sera retenté avec un délai croissant. 401 → le jeton est rafraîchi, puis nouvelle tentative. 4xx de validation (422) → l'élément passe à `failed`, n'est plus retenté et l'utilisateur est prévenu | ⬜ proposition | U |
| OFF-10 | Les posts `pending` apparaissent dans la grille Posts du profil et en tête de l'Accueil avec un **badge « En attente de synchro »** (et leur nouveau spot dans « Spots créés »). Un bandeau hors-ligne affiche « {n} en attente » | ⬜ (`core.js:63,81`, `BRIEF.md` parcours 4) | W |
| OFF-11 | La file survit au redémarrage de l'app | ⬜ | U |
| OFF-12 | Notes, commentaires, J'aime, abonnements, signalements et messages hors-ligne : non mis en file. Le message `NetworkFailure` traduit s'affiche (MSG-15) | ⬜ proposition | U |
| OFF-13 | Les favoris (signets de spot) et le marquage « lu » des notifications hors-ligne passent par la file d'écriture native du SDK Firestore (voir FAV-04) | ⬜ | I |
| OFF-14 | **File v2** : un élément = un post (UUID, légende, `spotId` existant **ou** nouveau spot avec son UUID et ses champs, chemins **locaux** des médias et des posters copiés dans le dossier de l'app, ordre des médias), à l'état `pending`. **Proposition** : 500 Mo de médias en file au plus, au-delà la création est refusée avec un message | ⬜ proposition (base locale à choisir) | U |
| OFF-15 | Ordre de synchronisation : (1) chaque média et chaque poster est envoyé par `POST /media`, et l'URL obtenue est **mémorisée** dans l'élément ; (2) si l'élément contient un nouveau spot, `POST /spots` avec son UUID ; (3) `POST /posts` avec l'UUID du post. Une étape n'est lancée que si la précédente a réussi ; une reprise repart de la première étape non terminée | ⬜ | U |
| OFF-16 | 201 **et** 200 sont des succès pour `POST /spots` et `POST /posts`. Après le succès de `POST /posts`, l'élément sort de la file et les fichiers locaux sont supprimés | ⬜ | U |
| OFF-17 | Anti-doublon hors-ligne : contrôle SPOT-24 sur les spots en cache seulement ; le serveur ne bloque pas au moment de la synchronisation | ⬜ | U |
| OFF-18 | Si le spot choisi a été fusionné pendant que le post attendait, `POST /posts` le rattache au spot conservé (POST-02) et l'app affiche le `spotId` renvoyé | ⬜ proposition | A, U |
| OFF-19 | Si l'utilisateur a été suspendu entre-temps, le 403 `suspended` fait passer l'élément à `failed` (pas de nouvel essai) et l'utilisateur est prévenu | ⬜ | U |

### 3.12 SHARE : partage

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| SHARE-01 | Format du lien : `https://spotshare.app/spot/<id>`, où `<id>` est l'UUID en minuscules | ⬜ proposition (domaine à valider, voir §8) | U |
| SHARE-02 | Le bouton Partager ouvre le share sheet natif avec le texte « <titre> — <lien> » | ⬜ (sujet §2.5) | W |
| SHARE-03 | L'ouverture du lien mène à la route `/spot/<id>`. Un utilisateur déconnecté passe par `/login`, puis **revient** sur `/spot/<id>` | ⬜ proposition (voir ⚠️ E20) | U |
| SHARE-04 | Lien vers un id inconnu → DET-04 | ⬜ | W |
| SHARE-05 | Lien d'un post : `<domaine>/post/<id>` → route `/post/<id>` (DET-09), avec le même retour après connexion que SHARE-03 | ⬜ proposition | U |
| SHARE-06 | **Partage vers une conversation** : la feuille de partage liste les conversations récentes et « Nouvelle conversation » ; choisir une conversation envoie un message `spotId` ou `postId` (MSG-03) | ⬜ (`BRIEF.md` parcours 1) | W |
| SHARE-07 | **Partage externe** d'un post : share sheet natif avec « <légende tronquée à 80> — <lien du post> » | ⬜ | W |
| SHARE-08 | Lien vers un post masqué → « Publication indisponible » ; vers un spot fusionné → redirection vers le spot conservé | ⬜ | W |

### 3.13 PREF : préférences

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| PREF-01 | Valeurs du mode : `system`, `light`, `dark`. Stockées dans SharedPreferences sous la clé `themeMode` (nom de l'enum) | ✅ `settings_repository_impl.dart:12,16-21`, `app_theme_mode.dart:6-9` | U |
| PREF-02 | Mode par défaut (clé absente) : `system` | ✅ `app_theme_mode.dart:11-14` | U |
| PREF-03 | Valeur stockée invalide (`'blue'`, `''`, `'Dark'`) → `system` | ✅ `app_theme_mode.dart:13` | U |
| PREF-04 | `system` suit le réglage de l'OS : avec `platformBrightness = dark`, le thème actif est `AppTheme.dark`, et inversement | ✅ `app.dart:20-22,31-35` | W |
| PREF-05 | Langue : `'fr'`, `'en'` ou `null` (suivre le téléphone), sous la clé `language`. Choisir « Système » **supprime** la clé | ✅ `settings_repository_impl.dart:13,24-33`, `language_selector.dart:28-30` | U |
| PREF-06 | Langue par défaut : aujourd'hui `null`, donc la langue du téléphone (si elle n'est ni fr ni en, Flutter prend la première locale supportée). La maquette prévoit `fr` | 🟡 voir ⚠️ E11 | U |
| PREF-07 | Langue stockée invalide (`'de'`) → traitée comme le défaut (PREF-06) | ⬜ proposition (non contrôlé aujourd'hui) | U |
| PREF-08 | **Persistance après redémarrage** : les préférences sont lues de façon synchrone au démarrage (SharedPreferences chargé dans `main()`). Aucun flash du mauvais thème ou de la mauvaise langue | ✅ `main.dart:25-30`, `settings_providers.dart:19,34` | U, I |
| PREF-09 | Un changement s'applique immédiatement, sans redémarrage. Seuls `MaterialApp` et le sélecteur concerné sont reconstruits | ✅ `settings_providers.dart:21-24,36-39`, `app.dart:16,22` | W |
| PREF-10 | **Palette de couleurs** : `sunset` (défaut), `vinyl`, `ghost`, `ocean`, `grape`. Elle est persistée, et une valeur invalide → `sunset`. Chaque palette existe en clair et en sombre | ⬜ (`core.js:5-14,37`). L'app utilise un seed teal unique (`app_theme.dart:5`) | U, W |
| PREF-11 | Le mode et la palette sont indépendants : les 15 combinaisons (5 palettes × 3 modes) fonctionnent | ⬜ | W |
| PREF-12 | La langue écrite dans le profil à sa création est la langue enregistrée, sinon celle du téléphone (`fr` si le téléphone est en français, `en` sinon) | ✅ `auth_controller.dart:69-74` | U |
| PREF-13 | Locales supportées : exactement `fr` et `en`. Toutes les chaînes passent par `context.l10n`, et les deux ARB ont les mêmes clés | ✅ `l10n.yaml`, `lib/l10n/*.arb` | U |

### 3.14 API : contrat HTTP

Base : `AppConfig.apiUrl` (`https://hainu.fr/spotshare/api`, modifiable avec `--dart-define=API_URL`). Les corps sont en JSON camelCase.

| Méthode | Chemin | Auth | Corps de la requête | Succès | Erreurs |
|---|---|---|---|---|---|
| GET | `/health` | non | — | 200 `{"status":"ok"}` | — |
| POST | `/spots` | Bearer | `SpotCreate` (§2.4) | **201** `{"id"}` (création) / **200** `{"id"}` (déjà présent) | 401, 422 |
| DELETE | `/spots/{spotId}` | Bearer | — | **204** (sans corps) | 401, 403, 404 |
| PUT | `/spots/{spotId}/rating` | Bearer | `{"value": 1..5}` | 200 `{"ratingCount","ratingAverage"}` | 401, 404, 422 |
| POST | `/spots/{spotId}/comments` | Bearer | `{"text"}` | **201** `{"id"}` | 401, 404, 422 |
| DELETE | `/spots/{spotId}/comments/{commentId}` | Bearer | — | **204** | 401, 403, 404 |
| POST | `/photos` | Bearer | multipart, champ `file` | **201** `{"url"}` | 401, 413, 415, 422 |
| GET | `/geocode/search?q&lang` | Bearer | — | 200 `[{"label","lat","lng"}]` (5 au plus) | 401, 422, 502 |
| GET | `/geocode/reverse?lat&lng&lang` | Bearer | — | 200 `Place` ou `null` | 401, 422, 502 |
| GET | `/uploads/{fichier}` | non | — | 200 (image) | 404 |
| PATCH | `/spots/{spotId}` | Bearer | champs modifiables | 200 | 401, 403, 404, 422 (⬜ remplacé par le contrat v2 ci-dessous) |

Le tableau ci-dessus est le contrat **v1 en place**.

#### Contrat API v2 (✅ `server/API_V2.md`)

Principe inchangé : **l'app lit Firestore directement, l'API écrit**. Toutes les routes exigent `Authorization: Bearer`. Toute écriture d'un utilisateur suspendu → **403** `code = "suspended"` (ROLE-05). « Mod » = `moderator` ou `admin` ; « Admin » = `admin` seulement ; sinon 403 `code = "forbidden_role"`.

| Méthode | Chemin | Rôle | Corps | Succès | Erreurs | Règles |
|---|---|---|---|---|---|---|
| POST | `/media` | user | multipart `file` (image ou vidéo) | **201** `{"url","type","durationSec?","width?","height?"}` | 401, 403, 413, 415, 422 | MEDIA-01 à MEDIA-03 |
| POST | `/photos` | user | multipart `file` (image) | 201 `{"url"}` | 401, 413, 415 | PHOTO-* (conservé pour les avatars) |
| POST | `/spots` | user | `{id?, title, description, category, address, location, tags}` | **201** / **200** `{"id"}` | 401, 403, 422 | SPOT-02 à SPOT-08, SPOT-12, SPOT-20 |
| PATCH | `/spots/{id}` | créateur ou Mod | sous-ensemble des champs éditables | 200 `{"id"}` | 401, 403, 404, 409, 422 | SPOT-21 |
| DELETE | `/spots/{id}` | créateur (sans posts d'autrui) ou Mod | — | **204** | 401, 403, 404, 409 | SPOT-22, SPOT-23 |
| PUT | `/spots/{id}/rating` | user | `{"value"}` | 200 `{"ratingCount","ratingAverage"}` | 401, 403, 404, 422 | NOTE-* |
| POST | `/spots/{id}/suggestions` | user qui ne peut pas modifier | `{changes, reason}` | **201** `{"id"}` | 400, 401, 403, 404, 409, 422 | MOD-01 à MOD-03 |
| POST | `/posts` | user | `{id?, spotId, media[], caption}` | **201** / **200** `{"id","spotId"}` | 401, 403, 404, 422 | POST-01 à POST-06 |
| PATCH | `/posts/{id}` | auteur | `{caption}` | 200 | 401, 403, 404, 422 | POST-08 |
| DELETE | `/posts/{id}` | auteur ou Mod | — | **204** | 401, 403, 404 | POST-07 |
| PUT / DELETE | `/posts/{id}/like` | user | — | 200 `{"liked","likeCount"}` | 401, 403, 404 | POST-09 |
| POST | `/posts/{id}/comments` | user | `{"text"}` | **201** `{"id"}` | 401, 403, 404, 422 | COM-08 à COM-10 |
| DELETE | `/posts/{id}/comments/{cid}` | auteur du commentaire, auteur du post ou Mod | — | **204** | 401, 403, 404 | COM-11 |
| POST | `/reports` | user | `{targetType, targetId, postId?, reason, details}` | **201** / **200** `{"id","autoHidden"}` | 401, 403, 404, 422 | MOD-08 à MOD-10 |
| PUT / DELETE | `/users/{uid}/follow` | user | — | 200 `{"following","followerCount"}` | 401, 403, 404, 422 | FOLLOW-01 à FOLLOW-03 |
| PUT | `/me/handle` | user | `{"handle"}` | 200 `{"handle"}` | 401, 409, 422 | PROF-14 |
| POST | `/conversations` | user | `{participantIds[], name?}` | **201** / **200** `{"id"}` | 401, 403, 404, 422 | MSG-01, MSG-02 |
| POST | `/conversations/{id}/messages` | participant | `{text}` ou `{spotId}` ou `{postId}` | **201** `{"id"}` | 401, 403, 404, 422 | MSG-03 à MSG-05 |
| POST | `/conversations/{id}/read` | participant | — | **204** | 401, 403, 404 | MSG-09 |
| POST | `/admin/suggestions/{id}/approve` | Mod | — | 200 | 401, 403, 404, 409 | MOD-04 |
| POST | `/admin/suggestions/{id}/reject` | Mod | `{"reason"}` | 200 | 401, 403, 404, 409, 422 | MOD-05 |
| POST | `/admin/posts/{id}/hide` · `/unhide` | Mod | — | 200 | 401, 403, 404 | MOD-12, MOD-13 |
| POST | `/admin/reports/dismiss` | Mod | `{targetType, targetId}` | 200 `{"dismissed": n}` | 401, 403, 404 | MOD-12 |
| POST | `/admin/users/{uid}/suspend` · `/reactivate` | Mod (limites MOD-14) | `{"reason"}` (suspend) | 200 | 401, 403, 404, 422 | MOD-14, ROLE-06 |
| POST | `/admin/spots/{id}/merge` | Mod | `{"targetId"}` | 200 `{"into","movedPosts"}` | 401, 403, 404, 409, 422 | MOD-15 |
| PUT | `/admin/users/{uid}/role` | **Admin** | `{"role"}` | 200 | 401, 403, 404, 409, 422 | ROLE-04 |
| PUT | `/admin/settings/moderation` | **Admin** | `{"autoHideThreshold"}` | 200 | 401, 403, 422 | MOD-18 |
| GET | `/admin/stats` | Mod | — | 200 `{kpis, activity14d, topSpots}` | 401, 403 | BO-02 à BO-04 |

Écritures **directes** par le client (règles Firestore, SEC v2) : champs éditables du profil, favoris, et le champ `read` des notifications. Tout le reste passe par l'API. La messagerie passe aussi par l'API pour les écritures (justification en §3.20).

**Format des erreurs** : toujours `{"detail": ...}`.
- Erreur métier (`HTTPException`) : `detail` est une chaîne, par exemple `"Spot introuvable"`.
- Erreur de validation 422 (Pydantic) : `detail` est une liste `[{"type","loc","msg","input",...}]`.

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| API-01 | Requête : en-tête `Accept: application/json`. `Authorization: Bearer` si un jeton existe. Si un corps est présent, `Content-Type: application/json` et corps encodé en JSON | ✅ `api_client.dart:47-57` | U |
| API-02 | Réponse 2xx : JSON décodé en UTF-8. Corps vide (204) → `null` | ✅ `api_client.dart:76-81` | U |
| API-03 | Statut → `Failure` : 401 → `UnauthorizedFailure`, 403 → `ForbiddenFailure`, 404 → `NotFoundFailure`, 400 ou 422 → `ValidationFailure(message)`. Tout autre statut (413, 415, 500, 502…) → `ServerFailure(statusCode)` | ✅ `api_client.dart:82-88` | U |
| API-04 | Message de `ValidationFailure` : si `detail` est une chaîne, elle est reprise. Si c'est une liste, les `msg` sont joints par `\n`. Sinon `'Invalid request'` | ✅ `api_client.dart:93-100` | U |
| API-05 | `http.ClientException` ou timeout (**15 s**) → `NetworkFailure` | ✅ `api_client.dart:60-69`, `app_config.dart:18` | U |
| API-06 | Une erreur dont le corps n'est pas du JSON (page HTML de nginx en 413 ou 502) produit quand même une `Failure` adaptée au statut, et jamais une `FormatException` | ⬜ (voir ⚠️ E2) | U |
| API-07 | Chaque `Failure` a un message traduit. Le `switch` sur la classe scellée est exhaustif. Une erreur qui n'est pas une `Failure` → `errorUnknown` | ✅ `failure_message.dart:5-30` | U |
| API-08 | Jeton présent mais invalide ou expiré → 401 `"Jeton invalide ou expiré"` | ✅ `auth.py:26-29` | A |
| API-09 | `authorName` vient du claim `name`, sinon de `email`, sinon `"Anonyme"`. `authorAvatarUrl` vient de `picture` | ✅ `auth.py:30-34` | A |
| API-10 | En-tête `Authorization` absent ou d'un autre schéma (`Basic …`) → **401** | ✅ `requirements.txt:1` (`fastapi>=0.122`, ⚠️ E1 corrigé), `auth.py:24`. Pas de test | A |
| API-11 | Les écritures de `spots`, `comments` et `ratings` passent **uniquement** par l'API (Admin SDK) | ✅ `firestore.rules:19,23,28` | R |
| API-12 | v2 : les écritures de `posts/**`, `follows`, `conversations/**`, `editSuggestions`, `reports`, `auditLog`, `settings`, `handles`, des notifications (hors `read`) et des champs protégés du profil passent **uniquement** par l'API | ✅ `firestore.rules` v2 | R |
| API-13 | Contrôle de rôle côté API : route Mod appelée par un `user` → 403 ; route Admin appelée par un `moderator` → 403. Le rôle est lu dans le claim `role` du jeton vérifié | ✅ `auth.Moderator`, `auth.Admin` (rôle lu dans `users/{uid}`, décision 23) | A |
| API-14 | Côté app, un 403 avec `code = "suspended"` donne une `SuspendedFailure` traduite (« Votre compte est suspendu »), distincte de `ForbiddenFailure` ; un 409 donne une `ConflictFailure` avec le `detail` | ⬜ proposition (étend API-03) | U |

### 3.15 SEC : règles Firestore (matrice v1 en place, puis matrice v2)

Légende : ✔ autorisé, ✘ refusé. « Autre » = utilisateur connecté qui n'est pas le propriétaire. « Proprio » = `request.auth.uid == {uid}` du chemin. Pour `spots/**`, le « proprio » est l'auteur du spot.

| ID | Chemin | Opération | Non connecté | Connecté (autre) | Proprio / auteur | Source |
|---|---|---|---|---|---|---|
| SEC-01 | `spots/{id}` | get, list | ✘ | ✔ | ✔ | `firestore.rules:18` |
| SEC-02 | `spots/{id}` | create, update, delete | ✘ | ✘ | ✘ (même l'auteur) | `:19` |
| SEC-03 | ~~`spots/{id}/comments/{c}`~~ — remplacé par SEC-16 (commentaires sur les posts) | get, list | ✘ | ✔ | ✔ | `:22` |
| SEC-04 | ~~`spots/{id}/comments/{c}`~~ — remplacé par SEC-16 | create, update, delete | ✘ | ✘ | ✘ | `:23` |
| SEC-05 | `spots/{id}/ratings/{uid}` | get, list | ✘ | ✔ | ✔ | `:27` |
| SEC-06 | `spots/{id}/ratings/{uid}` | create, update, delete | ✘ | ✘ | ✘ | `:28` |
| SEC-07 | `users/{uid}` | get, list | ✘ | ✔ | ✔ | `:33` |
| SEC-08 | ~~`users/{uid}` create, update (données valides, PROF-03 à PROF-05)~~ — remplacé par SEC-19 | create, update | ✘ | ✘ | ✔ | `:34-39` |
| SEC-09 | ~~`users/{uid}` avec une clé interdite, `displayName` de 51 car., `bio` de 301 car.~~ — remplacé par SEC-20 | create, update | ✘ | ✘ | ✘ | `:35-39` |
| SEC-10 | `users/{uid}` | delete | ✘ | ✘ | ✘ | `:40` |
| SEC-11 | `users/{uid}/favorites/{spotId}` | get, list, create, update, delete | ✘ | ✘ | ✔ | `:42-44` |
| SEC-12 | tout autre chemin (ex. `admin/x`, `foo/bar`) | read, write | ✘ | ✘ | — | refus par défaut |

Cas limites à couvrir : `update` du profil avec `{displayName: 'x'*50}` → ✔, et avec `'x'*51` → ✘. `create` du profil sans `displayName` ni `bio` → ✔ (valeurs par défaut `''`). Un profil existant qui contient déjà une clé interdite bloque tout `update`, car les règles vérifient le document **résultant**.

#### Règles Firestore v2 : matrice rôles × collections (✅ `firestore.rules`, rôle lu par `get()` dans `users/{uid}`, décision 23)

Légende : **R** = lecture (get, list), **W** = écriture client (create, update, delete), ✔ autorisé, ✘ refusé. « Anonyme » = non connecté. « User » = connecté, rôle `user`, sans lien avec le document. « Proprio » = `request.auth.uid` est le propriétaire du chemin (ou l'auteur, ou un participant). « Mod » = claim `role ∈ {moderator, admin}`. « Admin » = claim `role == admin`. Les écritures marquées ✘ partout sont faites par l'API (Admin SDK, qui n'est pas soumis aux règles). Fonctions proposées :

```
function role()  { return request.auth.token.get('role', 'user'); }
function isMod() { return signedIn() && role() in ['moderator', 'admin']; }
```

| ID | Collection | Op. | Anonyme | User | Proprio / auteur / participant | Mod | Admin |
|---|---|---|---|---|---|---|---|
| SEC-13 | `spots/{id}` (y compris `merged`) | R | ✘ | ✔ | ✔ | ✔ | ✔ |
| SEC-13 | `spots/{id}` | W | ✘ | ✘ | ✘ | ✘ | ✘ |
| SEC-14 | `spots/{id}/ratings/{uid}` | R | ✘ | ✔ (§8.2, E15) | ✔ | ✔ | ✔ |
| SEC-14 | `spots/{id}/ratings/{uid}` | W | ✘ | ✘ | ✘ | ✘ | ✘ |
| SEC-15 | `posts/{id}` visible (`hidden == false`) | R | ✘ | ✔ | ✔ | ✔ | ✔ |
| SEC-15 | `posts/{id}` masqué | R | ✘ | ✘ | ✔ (auteur) | ✔ | ✔ |
| SEC-15 | `posts/{id}` | W | ✘ | ✘ | ✘ | ✘ | ✘ |
| SEC-16 | `posts/{id}/comments/{c}`, `posts/{id}/likes/{uid}` | R | ✘ | ✔ | ✔ | ✔ | ✔ |
| SEC-16 | `posts/{id}/comments/{c}`, `posts/{id}/likes/{uid}` | W | ✘ | ✘ | ✘ | ✘ | ✘ |
| SEC-17 | `users/{uid}` | R | ✘ | ✔ | ✔ | ✔ | ✔ |
| SEC-18 | `users/{uid}` | delete | ✘ | ✘ | ✘ | ✘ | ✘ |
| SEC-19 | `users/{uid}` champs éditables (`displayName`, `bio`, `avatarUrl`, `language`, `themeMode` ; `createdAt` à la création) | create, update | ✘ | ✘ | ✔ | ✘ | ✘ |
| SEC-20 | `users/{uid}` `role`, `status`, `handle`, `suspended*`, compteurs | create, update | ✘ | ✘ | ✘ | ✘ | ✘ |
| SEC-21 | `users/{uid}/favorites/{spotId}` | R, W | ✘ | ✘ | ✔ | ✘ | ✘ |
| SEC-22 | `users/{uid}/notifications/{n}` | R | ✘ | ✘ | ✔ | ✘ | ✘ |
| SEC-23 | `users/{uid}/notifications/{n}` | create, delete | ✘ | ✘ | ✘ | ✘ | ✘ |
| SEC-24 | `users/{uid}/notifications/{n}` | update de `read` **seul** (`affectedKeys().hasOnly(['read'])`, booléen) | ✘ | ✘ | ✔ | ✘ | ✘ |
| SEC-25 | `follows/{id}`, `handles/{h}` | R | ✘ | ✔ | ✔ | ✔ | ✔ |
| SEC-25 | `follows/{id}`, `handles/{h}` | W | ✘ | ✘ | ✘ | ✘ | ✘ |
| SEC-26 | `conversations/{id}` | R | ✘ | ✘ | ✔ (`uid in participants`) | ✘ | ✘ |
| SEC-27 | `conversations/{id}/messages/{m}` | R | ✘ | ✘ | ✔ (participant, via `get()` du parent) | ✘ | ✘ |
| SEC-28 | `conversations/**` | W | ✘ | ✘ | ✘ | ✘ | ✘ |
| SEC-29 | `editSuggestions/{id}` | R | ✘ | ✘ | ✔ (auteur de la proposition) | ✔ | ✔ |
| SEC-30 | `reports/{id}` | R | ✘ | ✘ | ✔ (le signaleur, ses propres signalements) | ✔ | ✔ |
| SEC-31 | `auditLog/{id}` | R | ✘ | ✘ | — | ✔ | ✔ |
| SEC-32 | `settings/moderation` | R | ✘ | ✘ | — | ✔ | ✔ |
| SEC-33 | `editSuggestions`, `reports`, `auditLog`, `settings` | W | ✘ | ✘ | ✘ | ✘ | ✘ |
| SEC-34 | tout autre chemin | R, W | ✘ | ✘ | — | ✘ | ✘ |

Cas limites à couvrir :
- **SEC-15** : une requête `list` de `posts` sans `where('hidden', '==', false)` est **refusée** pour un `user` (les règles ne filtrent pas, elles valident la requête). L'app doit toujours ajouter ce filtre ; un modérateur peut lister sans filtre.
- **SEC-19 / SEC-20** : un profil qui contient `role: 'admin'` (écrit par l'API) reste modifiable par son propriétaire sur `bio` ; en revanche `update({role: 'admin'})`, `update({status: 'active'})` par un suspendu ou `update({followerCount: 999})` → ✘.
- **SEC-24** : `update({read: true})` → ✔ ; `update({read: true, type: 'like'})` → ✘ ; `update({read: 'yes'})` → ✘.
- **SEC-26** : un modérateur ne lit **pas** les conversations des autres (vie privée ; proposition, §8.2).
- Un claim `role` absent vaut `user` : un admin dont le jeton n'est pas encore rafraîchi est vu comme `user` (ROLE-04).

### 3.16 POST : posts (v2)

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| POST-01 | `POST /posts` avec `{id?, spotId, media[], caption}`, jeton obligatoire. `id` : UUID optionnel fourni par l'app (même règle que SPOT-02). Premier envoi → **201** `{"id","spotId"}`. Renvoi du même `id` → **200**, sans doublon ni réécriture | ✅ `routes/posts.py:create_post` | A |
| POST-02 | `spotId` doit désigner un spot existant → sinon **404** `"Spot introuvable"`. Si le spot est fusionné (`status = merged`), le post est rattaché au spot `mergedInto` et la réponse renvoie ce `spotId` (voir OFF-18) | ✅ `routes/posts.py:create_post` | A |
| POST-03 | `media` : 1 à 10 éléments (0 → 422, 11 → 422). Chaque `url` vient de `POST /media` **et** appartient à l'auteur (nom `<uid>_…`), sinon **403** `"Vous ne pouvez utiliser que vos propres médias"` (même principe que `spots.py:19-20`). `type` cohérent avec l'extension (`.jpg/.png/.webp` → `image`, `.mp4/.webm` → `video`), sinon 422. Une vidéo sans `posterUrl` → 422 | ✅ `entities/post.py:Media`, `routes/posts.py` | A, U |
| POST-04 | `caption` trimée, **0 à 2200** caractères. Vecteurs : `""`→201, 2200 car.→201, 2201 car.→422, `"  ok  "`→stockée `"ok"` | ✅ `entities/post.py` | A, U |
| POST-05 | Document écrit : champs validés, `authorId`, `authorName`, `authorAvatarUrl`, `hashtags`, `mentions`, `likeCount = commentCount = 0`, `hidden = false`, `createdAt` = horodatage serveur | ✅ `routes/posts.py:create_post` | A |
| POST-06 | Dans **la même transaction** que la création : `spots/{spotId}.postCount + 1`, `users/{uid}.postCount + 1`, puis recalcul de la couverture (SPOT-25) | ✅ `spot_repository.refresh_posts`, `user_repository.refresh_counters` (recalcul après l'écriture, pas dans la même transaction) | A, I |
| POST-07 | `DELETE /posts/{id}` : 404 si absent. Autorisé pour l'auteur ou un modérateur (403 sinon). Supprime le post, ses `likes`, ses `comments` et ses fichiers (MEDIA-11). Décrémente `postCount` du spot (si le post était visible) et de l'auteur, recalcule la couverture. Suppression par un modérateur → ligne `delete_post` au journal (MOD-16). Réponse **204** | ✅ `routes/posts.py:delete_post` | A |
| POST-08 | `PATCH /posts/{id}` : l'auteur modifie **la légende seulement** (mêmes bornes que POST-04, mentions et hashtags recalculés). Les médias et le spot ne sont pas modifiables. 403 pour un autre utilisateur, 404 si absent | ✅ `routes/posts.py:update_post` | A |
| POST-09 | **J'aime** : `PUT /posts/{id}/like` crée `likes/{uid}` et fait `likeCount + 1` dans une transaction ; **idempotent** (un 2e PUT ne change rien). `DELETE /posts/{id}/like` supprime et fait `likeCount − 1` ; idempotent. Réponse 200 `{"liked","likeCount"}`. Post absent, ou masqué pour un non-modérateur → 404 | ✅ `post_repository.set_like` | A |
| POST-10 | Vecteurs J'aime sur `p7` (`likeCount = 214`, `data.js:80`) enchaînés : A aime → 215 ; A aime encore → 215 ; B aime → 216 ; A retire → 215 ; A retire encore → 215 ; post inconnu → 404 | ✅ `tests/test_posts.py` | A, U |
| POST-11 | Un J'aime crée une notification `like` pour l'auteur du post, sauf s'il aime son propre post (NOTIF-03). Le J'aime est autorisé sur son propre post | ✅ `routes/posts.py:_set_like` | A |
| POST-12 | **Post masqué** : absent de l'Accueil, de l'Immersif, de la grille du spot, de la recherche, des résultats du repère de carte et du profil vu par les autres. Visible par son auteur (badge « Masqué par la modération ») et par les modérateurs. Exclu de `postCount` et de la couverture. Lien direct → « Publication indisponible » | 🟡 API et règles ✅ ; app ⬜ | A, R, W |
| POST-13 | **Mentions** : chaque `@pseudo` de la légende qui correspond à un `handle` existant est ajouté à `mentions` (sans doublon, sans soi-même, 10 au plus) et reçoit une notification `mention`. Un pseudo inconnu reste du texte | ✅ `entities/post.py:extract_handles`, `user_repository.uids_for_handles` | A, U |
| POST-14 | **Hashtags** : `#mot` (lettres, chiffres, `_`, `-`) extraits de la légende, en minuscules, sans doublon, 30 au plus. Vecteur : `"Golden #Hour à #paris #hour"` → `["hour","paris"]` | ✅ `entities/post.py:extract_hashtags` | U, A |
| POST-15 | **Parcours de création** (bouton + de la barre du haut) : 1. médias, 2. annotation, 3. choix du spot, 4. légende, puis Publier. Validation en temps réel ; Publier reste désactivé tant qu'il manque un média, un spot (existant ou nouveau spot valide) ou que la légende dépasse 2200 caractères | ⬜ (`BRIEF.md` parcours 4) | W |
| POST-16 | **Choix du spot** : suggestions = spots proches de la position GPS triés par distance croissante (même calcul que `spotsAround`, `data.js:210-213` ; **proposition** : rayon 1 km, 10 suggestions au plus), plus une recherche par nom (SEARCH-02). Sans GPS : recherche seulement (GEO-08). Les spots fusionnés sont exclus | ⬜ | U, W |
| POST-17 | **« Créer un nouveau spot »** : sous-formulaire nom (3 à 80), catégorie, position (GPS ou adresse), tags, description (SPOT-03 à SPOT-08, SPOT-17), puis contrôle anti-doublon SPOT-24. « Utiliser ce spot » abandonne le nouveau spot et sélectionne le spot existant | ⬜ | W |
| POST-18 | « Publier ici » depuis la page Spot ouvre la création avec ce spot présélectionné (l'étape 3 est sautée) | ⬜ | W |
| POST-19 | Utilisateur suspendu → `POST /posts` et `PATCH /posts/{id}` répondent **403** (ROLE-05) | ✅ `auth.ActiveUser` | A |
| POST-20 | Grille « Posts » du profil : posts de l'utilisateur, `createdAt` décroissant, badge ▶ sur ceux qui contiennent une vidéo. Les posts masqués n'apparaissent que pour leur auteur | ⬜ | U, W |

### 3.17 MEDIA : médias des posts (v2)

Le domaine PHOTO reste valable pour les images (avatars par `POST /photos`, images de post). MEDIA ajoute les vidéos et l'attachement aux posts.

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| MEDIA-01 | `POST /media` en multipart (champ `file`), jeton obligatoire. Format détecté par les **octets magiques** : images comme PHOTO-02 ; vidéos (**proposition**) MP4 = `ftyp` aux octets 4 à 7 → `.mp4`, WebM = `1A 45 DF A3` avec DocType `webm` → `.webm`. Tout autre format → **415** `"Format accepté : JPEG, PNG, WebP, MP4 ou WebM"`. Réponse **201** `{"url","type","durationSec?","width?","height?"}` | ✅ `storage.save_media` (MP4 seulement, décision 11) | A, U |
| MEDIA-02 | Tailles, bornes incluses : image ≤ **5 242 880** octets (5 Mio), vidéo ≤ **52 428 800** octets (50 Mio). Au-delà → **413** (`"Photo trop lourde (5 Mo maximum)"` ou `"Vidéo trop lourde (50 Mo maximum)"`). La taille est contrôlée avant le format (comme PHOTO-04) | ✅ `storage.save_media` | A |
| MEDIA-03 | **Durée vidéo ≤ 60 s, contrôlée côté serveur** (ffprobe) : 60,0 s → 201, 60,04 s → **422** `"Vidéo trop longue (60 s maximum)"`. Vidéo illisible ou sans durée → 415 | ✅ `storage.save_media` (ffprobe s'il est installé, sinon `durationSec` de l'app) | A |
| MEDIA-04 | **Même contrôle côté client** avant l'envoi : une vidéo de plus de 60 s est refusée dès la sélection, avec un message traduit, sans appel réseau | ⬜ (`BRIEF.md` parcours 4.1) | U, W |
| MEDIA-05 | Chaque vidéo a une image `posterUrl` (JPEG ≤ 5 Mio, envoyée par `POST /media` comme une image). **Proposition** : extraite côté client (première image), voir §8.2 | ⬜ | U |
| MEDIA-06 | Nom de fichier `<uid>_<uuid4><ext>`, comme PHOTO-05 : on vérifie à l'attachement (POST-03) que le média appartient à l'auteur | ✅ `storage.is_owned_by`, `routes/posts.py` | A |
| MEDIA-07 | Un post a 1 à 10 médias, photos et vidéos mélangés. L'ordre est réglable avant publication et conservé. Le 11e ajout est refusé dans l'interface | ⬜ | U, W |
| MEDIA-08 | **Annotation** : dessin sur les photos seulement, fusionné dans l'image exportée, puis compression sous 5 Mio. Les vidéos ne s'annotent pas : elles n'affichent qu'un aperçu | ⬜ (remplace PHOTO-08) | W, U |
| MEDIA-09 | **Lecture** : une vidéo démarre seule, **sans le son**, quand elle est visible (**proposition** : ≥ 60 % de sa surface), et se met en pause dès qu'elle ne l'est plus. Une seule vidéo joue à la fois. Bouton son (état conservé pendant la session), barre de progression et durée affichées, lecture en boucle | ⬜ (`BRIEF.md` parcours 1 et 2) | W |
| MEDIA-10 | Hors-ligne ou vidéo non chargée : le `poster` s'affiche avec une icône ▶, sans crash | ⬜ proposition | W |
| MEDIA-11 | Les fichiers d'un post (médias et posters) sont supprimés avec le post, et seulement ceux de l'auteur du post. Un post masqué garde ses fichiers | ✅ `post_repository.delete` | A |
| MEDIA-12 | Fichier envoyé mais jamais attaché à un post : supprimé au bout de 24 h par une tâche planifiée | ⬜ proposition | A |
| MEDIA-13 | nginx accepte des corps de **51 Mo** sur `/media` (6 Mo ailleurs). Au-delà, l'app reçoit un 413 HTML géré par API-06 | ⬜ (aujourd'hui `client_max_body_size 6M`) | I |
| MEDIA-14 | Les vidéos sont servies avec les requêtes **Range** (réponse 206) pour la lecture progressive et la recherche dans la vidéo. **Proposition** : faire servir `/uploads` directement par nginx | ⬜ | I |
| MEDIA-15 | Côté app : 413 → « Fichier trop lourd », 415 → « Format non supporté », 422 de durée → « Vidéo trop longue (60 s maximum) » | ⬜ (étend PHOTO-10) | U |

### 3.18 MOD : propositions de modification, signalements, modération (v2)

**Propositions de modification**

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| MOD-01 | `POST /spots/{id}/suggestions` avec `{changes: {champ: nouvelleValeur}, reason}`. Champs autorisés : `title`, `description`, `category`, `address`, `location`, `tags` ; un autre champ → 422. Chaque valeur suit SPOT-03 à SPOT-08. Au moins un champ doit **différer** de la valeur actuelle, sinon 422. `reason` trimée, 0 à 500 caractères. Réponse **201** `{"id"}`. Spot absent → 404, fusionné → 409 | ✅ `routes/spots.py:suggest_edit` | A |
| MOD-02 | Si l'utilisateur peut modifier directement (`canEditSpot`, ROLE-03) → **400** `"Modifiez le spot directement"` : l'app affiche « Modifier », jamais « Proposer » | ✅ `routes/spots.py:suggest_edit` | A, W |
| MOD-03 | Document : `changes` stocké en `{from, to}` (`from` = valeur courante au moment de la soumission), `status = pending`. **Proposition** : une seule proposition en attente par utilisateur et par spot (409 sinon) | ✅ `routes/spots.py`, `suggestion_repository` | A |
| MOD-04 | **Approuver** (`POST /admin/suggestions/{id}/approve`, modérateur ou admin) : seulement si `pending` (409 sinon). Les valeurs `to` sont appliquées au spot dans une transaction ; si un champ a changé depuis la soumission (valeur ≠ `from`) → **409** `"La fiche a changé depuis la proposition"`. Puis `status = approved`, `reviewedBy`, `reviewedAt`, notification `edit_approved` à l'auteur, journal `approve_edit` | ✅ `suggestion_repository.approve` | A |
| MOD-05 | **Refuser** (`POST /admin/suggestions/{id}/reject` avec `{reason}`, motif obligatoire de 1 à 500 caractères) : `status = rejected`, `rejectReason`, notification `edit_rejected` avec le motif, journal `reject_edit`. Le spot n'est pas modifié | ✅ `routes/admin_moderation.py` | A |
| MOD-06 | Un utilisateur (rôle `user`) → 403 sur approve et reject | ✅ `auth.Moderator` | A |
| MOD-07 | Si le spot est fusionné ou supprimé, ses propositions en attente passent à `rejected` avec `rejectReason = "spot_merged"` ou `"spot_deleted"` | ✅ `suggestion_repository.close_pending_for_spot` | A |

**Signalements**

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| MOD-08 | `POST /reports` avec `{targetType, targetId, postId?, reason, details}`. `targetType ∈ {post, comment, spot, user}`, `reason ∈ {spam, inappropriate, wrong_info, duplicate, other}` (autre valeur → 422), `details` 0 à 500. Cible absente → 404. **Proposition** : signaler son propre contenu ou soi-même → 422. Réponse **201** `{"id"}` | ✅ `routes/reports.py` | A |
| MOD-09 | Un seul signalement ouvert par personne et par cible (ID déterministe) : le même utilisateur qui signale deux fois → **200**, et il n'est compté qu'une fois | ✅ `report_repository.save` | A |
| MOD-10 | **Masquage automatique** : quand le nombre de **signaleurs distincts** avec un signalement `open` sur un **post** atteint `autoHideThreshold` (défaut 3, réglable, 0 = désactivé), le post est masqué (`hidden = true`, `hiddenBy = "auto"`), `postCount` et la couverture du spot sont recalculés, et le journal reçoit `auto_hide_post` avec `actorId = "system"`. La réponse du 3e signalement contient `"autoHidden": true`. Voir les vecteurs en §5.4 | ✅ `routes/reports.py:_auto_hide` | A |
| MOD-11 | Les signalements sont **regroupés par cible** dans le back-office, avec leur nombre et l'aperçu de la cible (BO-06) | ⬜ | W |

**Actions de modération** (toutes réservées aux modérateurs et admins, 403 sinon)

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| MOD-12 | Actions : masquer ou réafficher un post (`POST /admin/posts/{id}/hide` et `/unhide`), supprimer un commentaire (`DELETE /posts/{pid}/comments/{cid}` avec les droits de modérateur), suspendre ou réactiver un utilisateur, fusionner deux spots, classer sans suite (`POST /admin/reports/dismiss` avec `{targetType, targetId}`). Une action sur une cible passe **tous** ses signalements ouverts à `resolved` (ou `dismissed` pour « classer sans suite ») et envoie une notification `report_resolved` à chaque signaleur | ✅ `routes/admin_moderation.py`, `report_repository.close_and_notify` | A |
| MOD-13 | **Réafficher** un post masqué (automatiquement ou non) : `hidden = false`, compteurs et couverture recalculés, signalements ouverts → `dismissed`, journal `unhide_post`. Seuls les signalements créés **après** ce réaffichage comptent pour un nouveau masquage automatique | ✅ `routes/admin_moderation.py:_set_hidden` | A |
| MOD-14 | **Suspendre** (`POST /admin/users/{uid}/suspend` avec `{reason}`) / **réactiver** (`/reactivate`) : `status`, `suspendedAt`, `suspendedReason`. Un modérateur ne peut suspendre ni un modérateur ni un admin (403) ; personne ne peut se suspendre soi-même (422). Les posts existants restent visibles (proposition, §8.2) | ✅ `routes/admin_users.py` | A |
| MOD-15 | **Fusionner** (`POST /admin/spots/{sourceId}/merge` avec `{targetId}`) : les deux spots existent et sont `active`, `source ≠ target` (422 sinon). Les posts de la source passent sur la cible (`spotId`). Les notes sont réunies par utilisateur ; si un utilisateur a noté les deux, **la note de la cible est gardée**. `postCount`, `ratingCount`, `ratingSum`, `ratingAverage` et `ratingHistogram` de la cible sont **recalculés** à partir des données. Les favoris sont déplacés sans doublon. La source devient `status = merged`, `mergedInto = targetId`. Les signalements ouverts de la source sont résolus, ses propositions fermées (MOD-07), la couverture recalculée, et le journal reçoit `merge_spots` avec `{into, movedPosts}`. Écritures par lots de 500 au plus, et une relance après un échec partiel doit donner le même résultat. Vecteur en §5.4 | ✅ `spot_repository.merge` | A, I |
| MOD-16 | **Journal d'audit** : chaque action de modération écrit une ligne `{actorId, action, targetType, targetId, details, createdAt}` dans le même lot que l'action. Elle n'est jamais modifiée ni supprimée, même par un admin, et elle est lisible par les modérateurs et les admins | ✅ `audit_repository.log` (écrit juste après l'action), règles ✅ | A, R |
| MOD-17 | Valeurs de `action` : `approve_edit`, `reject_edit`, `hide_post`, `unhide_post`, `auto_hide_post`, `delete_post`, `delete_comment`, `suspend_user`, `reactivate_user`, `merge_spots`, `dismiss_report`, `edit_spot` (modification directe par un modérateur d'un spot qu'il n'a pas créé), `delete_spot`, `change_role`, `update_settings` | ✅ `audit_repository.ACTIONS` (+ `resolve_report`) | A |
| MOD-18 | `PUT /admin/settings/moderation` avec `{autoHideThreshold}` (entier de 0 à 20), **admin seulement** (403 pour un modérateur), journal `update_settings` | ✅ `routes/admin_users.py:update_settings` | A |
| MOD-19 | Les motifs de signalement et les actions du journal sont traduits en FR et en EN | ⬜ | U |

### 3.19 ROLE : rôles et statut (v2)

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| ROLE-01 | Rôles `user` (défaut à l'inscription), `moderator`, `admin`. Source de vérité : custom claim `role` (absent = `user`), recopié dans `users/{uid}.role` (§2.7) | ✅ décision 23 : `users/{uid}.role` (pas de custom claim), `auth.get_member` | A, R |
| ROLE-02 | `isModerator(uid)` est vrai pour `moderator` et `admin`, faux sinon, et faux pour un uid inconnu (`data.js:198`) | 🟡 API ✅ `auth.CurrentUser.is_moderator` ; app ⬜ | U, A |
| ROLE-03 | `canEditSpot(uid, spot)` = `spot.authorId == uid` **ou** `isModerator(uid)` (`data.js:200`). **Proposition** : faux pour un utilisateur suspendu, même créateur. Vecteurs (`data.js`) : me (admin) sur s2 → vrai ; lea (modératrice) sur s5 → vrai ; yanis sur s3 (le sien) → vrai ; sarah sur s2 (le sien) → vrai ; tom sur s2 → **faux** ; nina sur s1 → **faux** | 🟡 API ✅ `routes/spots.py:can_edit` ; app ⬜ | U, A |
| ROLE-04 | **Seul un admin change un rôle** : `PUT /admin/users/{uid}/role` avec `{role}`. Modérateur → 403. Rôle inconnu → 422. Retirer le rôle admin au **dernier** admin → 409 (proposition). Le claim est mis à jour, la copie dans le profil aussi, le journal reçoit `change_role`, et l'app force le rafraîchissement du jeton au prochain démarrage | ✅ `routes/admin_users.py:change_role` (rôle lu à chaque requête : rien à rafraîchir) | A |
| ROLE-05 | **Utilisateur suspendu** : **403** `"Compte suspendu"` sur la création de post et de spot, la modification de post et de spot, le commentaire, le message, la création de conversation et la proposition de modification. **Proposition** : aussi sur J'aime, note, abonnement et signalement (§8.2). La lecture et la connexion restent possibles ; un bandeau « Compte suspendu » s'affiche | ✅ `auth.ActiveUser` | A, W |
| ROLE-06 | Suspension et réactivation par un modérateur ou un admin, avec les limites de MOD-14 | ✅ `routes/admin_users.py` | A |
| ROLE-07 | L'API lit `users/{uid}.status` à **chaque** écriture (pas le jeton), pour qu'une suspension s'applique immédiatement | ✅ `auth.get_member` | A |
| ROLE-08 | Interface : l'entrée Back-office (Paramètres sur mobile, barre latérale sur desktop) n'est visible que pour un modérateur ou un admin ; le choix du rôle dans la table Utilisateurs n'est actif que pour un admin | ⬜ | W |
| ROLE-09 | Un client ne peut jamais écrire `role`, `status`, `handle` ni les compteurs de son profil dans Firestore (PROF-13, SEC-20) | ✅ `firestore.rules` | R |
| ROLE-10 | Le corps d'un 403 porte un code machine : `{"detail": "...", "code": "suspended" \| "forbidden_role" \| "not_owner"}`, pour que l'app affiche le bon message | ✅ `errors.py` | A, U |

### 3.20 MSG : messagerie (v2)

**Choix d'architecture : écritures par l'API, lectures directes dans Firestore** (comme les spots). Justification :
- les règles d'écriture directe seraient longues et difficiles à expliquer : vérifier que l'expéditeur est participant, qu'il n'est pas suspendu (un `get()` sur le profil), qu'exactement un contenu est présent, que le spot ou le post partagé existe, puis mettre à jour `lastMessage` dans le même lot ;
- sans Cloud Functions (plan Spark), rien d'autre ne peut garder `lastMessage` et les notifications cohérents ;
- cela reste cohérent avec le reste de l'app : « le client lit Firestore, l'API écrit ».

Le prix à payer : un message n'est pas mis en file hors-ligne par le SDK (MSG-15). Les lectures restent en temps réel.

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| MSG-01 | **1-à-1** : `POST /conversations` avec `{participantIds: [autre]}`. Exactement 2 participants distincts (soi-même compris) ; se choisir soi-même → 422 ; utilisateur inconnu → 404. ID `dm_<uidMin>_<uidMax>` : si la conversation existe → **200** avec son id, sinon **201** | ✅ `routes/conversations.py` | A |
| MSG-02 | **Groupe** : 3 à 20 participants (créateur compris, ajouté automatiquement), `name` trimé de 1 à 50 caractères obligatoire (422 sinon). Toujours une nouvelle conversation (201) | ✅ `routes/conversations.py` | A |
| MSG-03 | `POST /conversations/{id}/messages` : **exactement un** contenu parmi `text` (trimé, 1 à 1000), `spotId` (spot `active`) ou `postId` (post visible). Aucun ou plusieurs → 422 ; cible absente → 404 | ✅ `entities/conversation.py` | A |
| MSG-04 | L'expéditeur doit être participant (**403** sinon) et ne pas être suspendu (403 `suspended`) | ✅ `routes/conversations.py` | A |
| MSG-05 | Dans le même lot que le message : `lastMessage = {preview, from, createdAt}` et `updatedAt` de la conversation. `preview` = texte tronqué à 80 caractères, ou « Spot partagé » / « Post partagé » | ✅ `conversation_repository.add_message` | A |
| MSG-06 | Liste des conversations : triée par `lastMessage.createdAt` décroissant, avec avatar (ou nom du groupe), dernier message et heure. Une conversation non lue est en gras. Recherche par nom de groupe ou de participant | ⬜ | U, W |
| MSG-07 | **Non lus** : un message est non lu pour `uid` si `from ≠ uid` et `createdAt > lastReadAt[uid]` (absent = jamais lu). La pastille de l'onglet Messages compte les **conversations** qui ont au moins un message non lu (proposition). Vecteurs en §5.4 | ⬜ | U |
| MSG-08 | **« Vu »** (1-à-1) : sous mon dernier message, « Vu » si `lastReadAt[autre] ≥ createdAt` de ce message (borne incluse). Groupe : « Vu par n » (proposition) | ⬜ | U, W |
| MSG-09 | Ouvrir une conversation appelle `POST /conversations/{id}/read`, qui met `lastReadAt[uid]` à l'heure serveur (**204**). Non-participant → 403 | ✅ `routes/conversations.py:mark_read` | A |
| MSG-10 | Un spot ou un post partagé s'affiche en **carte cliquable** (couverture ou premier média, titre ou légende). Un tap ouvre la page Spot ou le post. Cible masquée, supprimée ou fusionnée → « Contenu indisponible », ou redirection vers le spot conservé | ⬜ | W |
| MSG-11 | Les messages sont lus en temps réel dans Firestore (participants seulement, SEC-27), par pages de 30, `createdAt` décroissant | ⬜ | U, R |
| MSG-12 | « Nouvelle conversation » : choix d'utilisateurs ; « Message » depuis un profil ouvre le 1-à-1 existant ou le crée (MSG-01) | ⬜ | W |
| MSG-13 | Emoji rapides : un tap envoie l'emoji comme message `text` | ⬜ | W |
| MSG-14 | L'indicateur « en train d'écrire… » et la réponse automatique 2 s plus tard sont propres à la **maquette** : ils ne sont pas implémentés dans l'app | ⬜ proposition | — |
| MSG-15 | Hors-ligne : l'envoi échoue avec `NetworkFailure`, le message reste dans le champ et un bouton Réessayer s'affiche (pas de file) | ⬜ proposition | U, W |

### 3.21 NOTIF : notifications (v2)

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| NOTIF-01 | Types : `like`, `comment`, `follow`, `rating`, `mention`, `edit_approved`, `edit_rejected`, `report_resolved` (`data.js:146`). Tout autre type est refusé par l'API | ✅ `notification_repository.TYPES` | A |
| NOTIF-02 | Créées **uniquement par l'API** dans `users/{destinataire}/notifications`, avec `read = false` et `createdAt` = horodatage serveur | ✅ `notification_repository.notify`, règles ✅ | A, R |
| NOTIF-03 | Jamais de notification à soi-même (`actorId == destinataire` → rien n'est écrit) | ✅ `notification_repository.notify` | A |
| NOTIF-04 | Déclencheurs : J'aime → auteur du post ; commentaire → auteur du post (`text` = extrait de 100 caractères) ; abonnement → personne suivie ; **note** → créateur du spot, à la première note et à chaque changement de valeur (`value`) ; mention → chaque utilisateur mentionné ; `edit_approved` / `edit_rejected` → auteur de la proposition ; `report_resolved` → chaque signaleur (sans détail de l'action) | ✅ routes (like, comment, follow, rating, mention, suggestions, reports) | A |
| NOTIF-05 | `like` et `follow` ont un ID déterministe (`like_<acteur>_<post>`, `follow_<acteur>`) : aimer, retirer puis aimer à nouveau ne crée pas de doublon (la notification est remise à `read = false`) | ✅ `like_<acteur>_<post>`, `follow_<acteur>` | A |
| NOTIF-06 | Pastille du ♥ : nombre de notifications `read == false`. Vecteur `data.js:148-155` : n1, n2, n3 → **3** | ⬜ | U, W |
| NOTIF-07 | « Tout marquer comme lu » : toutes les notifications non lues passent à `read = true` (lot écrit par le client, SEC-24). La pastille passe à 0 | ⬜ | U, R |
| NOTIF-08 | Groupes **Aujourd'hui** (même jour calendaire, heure locale), **Cette semaine** (depuis le lundi 00:00 de la semaine en cours, hors aujourd'hui), **Plus tôt**. Vecteurs avec « maintenant » = jeudi 2026-12-10 12:00 Europe/Paris : Aujourd'hui n1, n2, n3 ; Cette semaine n4, n5, n6, n7 (n7 = lundi 12-07 10:00 heure de Paris) ; Plus tôt n8 (dimanche 12-06) | ⬜ proposition (semaine commençant le lundi) | U |
| NOTIF-09 | Un tap ouvre la cible : `like`, `comment`, `mention` → post ; `follow` → profil de l'acteur ; `rating`, `edit_approved`, `edit_rejected` → page Spot ; `report_resolved` → la cible si elle est encore visible. La notification passe à `read = true` | ⬜ | W |
| NOTIF-10 | Cible supprimée ou masquée → « Contenu indisponible » | ⬜ | W |
| NOTIF-11 | Rétention : 100 dernières notifications, ou 90 jours | ⬜ proposition | A |

### 3.22 FOLLOW : abonnements (v2)

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| FOLLOW-01 | `PUT /users/{uid}/follow` et `DELETE /users/{uid}/follow`, **idempotents**, réponse 200 `{"following","followerCount"}`. Se suivre soi-même → 422 ; utilisateur inconnu → 404 | ✅ `routes/users.py` | A |
| FOLLOW-02 | Document `follows/{follower}_{followed}`. `followingCount` du suiveur et `followerCount` du suivi changent dans la même transaction, seulement quand le document est réellement créé ou supprimé | ✅ `follow_repository.set_follow` | A |
| FOLLOW-03 | Un abonnement crée une notification `follow` (NOTIF-05) | ✅ `routes/users.py` | A |
| FOLLOW-04 | Profil d'un autre utilisateur : bouton « S'abonner » / « Abonné », mise à jour optimiste ; seul le bouton et le compteur sont reconstruits | ⬜ | W |
| FOLLOW-05 | Statistiques du profil : posts / spots créés / abonnés / abonnements. Vecteur : `FOLLOWING` de `me` = lea, yanis, nina (`data.js:119`) → abonnements = **3** | ⬜ | U |
| FOLLOW-06 | Un tap sur « abonnés » ou « abonnements » ouvre la liste correspondante | ⬜ proposition | W |
| FOLLOW-07 | Utilisateur suspendu → 403 sur l'abonnement (ROLE-05, proposition) | ✅ `auth.ActiveUser` | A |

### 3.23 SEARCH : recherche (v2)

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| SEARCH-01 | Onglets **Spots / Posts / Utilisateurs / Tags** ; changer d'onglet garde la requête | ⬜ (`BRIEF.md` parcours 6) | W |
| SEARCH-02 | Normalisation de la requête et des champs : trim, minuscules, accents retirés (`"Café"` ≡ `"cafe"`). Recherche à partir de 2 caractères, avec un délai de 300 ms après la dernière frappe | ⬜ proposition | U |
| SEARCH-03 | **Spots** : un mot du titre commence par la requête. Les spots fusionnés sont exclus. Chaque résultat affiche titre, catégorie, distance, note et **un bandeau de 3 vignettes** = premier média (le `poster` si c'est une vidéo) des 3 posts visibles les plus récents ; moins s'il y a moins de posts. Vecteurs : `"cafe"` → s2 (Café Loustic) ; `"ten"` → s7 ; vignettes de s1 = [poster `roof4` (p12), `roof1` (p1)] ; s2 = [`coffee1`] seulement (p17 est masqué) | ⬜ | U |
| SEARCH-04 | **Posts** : légende ou hashtag qui contient la requête ; les posts masqués sont exclus | ⬜ proposition | U |
| SEARCH-05 | **Utilisateurs** : `displayName` ou `handle` qui commence par la requête. Vecteur : `"lea"` → Léa Martin (`lea.explore`) | ⬜ | U |
| SEARCH-06 | **Tags** : union des tags de spot et des hashtags de post, avec leur nombre d'usages ; un tap ouvre les spots et posts portant ce tag. Vecteur : `"sunset"` → s1 et s8 ; `"specialty"` → s2 et s7 | ⬜ | U |
| SEARCH-07 | Champ vide : grille « Explorer » (posts visibles triés par `likeCount` décroissant, proposition) et historique des recherches récentes : 10 au plus, sans doublon, la plus récente en premier, stocké localement, avec un bouton Effacer | ⬜ | U, W |
| SEARCH-08 | Implémentation : Firestore n'a pas de recherche plein texte. **Proposition** : filtrage côté client sur les spots et utilisateurs déjà chargés (volume d'un projet d'école), et `array-contains` sur `tags` / `hashtags` (voir §8.2) | ⬜ proposition | U |

### 3.24 BO : back-office (v2)

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| BO-01 | Route `/admin/**` accessible seulement à un modérateur ou un admin ; sinon redirection vers `/home` (règle de redirection testable comme AUTH-18 à AUTH-21) | ⬜ | U |
| BO-02 | **Tableau de bord** : utilisateurs, spots, posts, posts vidéo (au moins un média vidéo), signalements ouverts, propositions en attente. Vecteurs `data.js` : 7 utilisateurs, 12 spots, 17 posts (masqués compris), **7** posts vidéo (p1, p3, p6, p8, p12, p13, p15), **3** signalements ouverts (r1, r2, r3, sur 2 cibles), **3** propositions en attente (e1, e2, e3). **Proposition** : servi par `GET /admin/stats` | 🟡 API ✅ `GET /admin/stats` ; app ⬜ | A, W |
| BO-03 | Graphique d'activité des 14 derniers jours (posts créés par jour), dessiné sans librairie lourde (`CustomPainter`) ; jours sans activité = 0 | ⬜ | U, W |
| BO-04 | Top des spots, triés par `postCount` puis `ratingCount` décroissants (proposition) | 🟡 API ✅ `stats_repository` ; app ⬜ | U |
| BO-05 | **Propositions** : liste filtrable par statut (`pending` par défaut), diff champ par champ (avant → après ; mini-carte avant/après pour `location`), Approuver, Refuser avec motif obligatoire (MOD-04, MOD-05) | ⬜ | W |
| BO-06 | **Signalements** regroupés par cible avec leur nombre et l'aperçu de la cible. Actions selon le type : post → masquer / réafficher ; commentaire → supprimer ; utilisateur → suspendre ; spot → fusionner, modifier ; tous → classer sans suite (MOD-12) | ⬜ | W |
| BO-07 | **Spots** : table triable et recherchable, édition directe (formulaire et carte pour déplacer le pin), fusion (choix du spot conservé, distance entre les deux affichée, confirmation) | ⬜ | W |
| BO-08 | **Posts** : table avec vignette, masquer / réafficher, lien vers le spot | ⬜ | W |
| BO-09 | **Utilisateurs** : table avec rôle et statut ; changer le rôle (admin seulement, ROLE-04) ; suspendre / réactiver (MOD-14) | ⬜ | W |
| BO-10 | **Journal d'audit** : lignes triées par `createdAt` décroissant ; chaque action faite dans le back-office ajoute une ligne visible tout de suite | ⬜ | W, I |
| BO-11 | Actions destructrices (suspendre, fusionner, supprimer, changer un rôle) : dialogue de confirmation | ⬜ proposition | W |
| BO-12 | Mêmes thème, palette et langue que l'app ; mise en page desktop et tablette (≥ 600 dp) ; utilisable sur téléphone en liste simple (proposition) | ⬜ | W |

### 3.25 NAV : navigation (v2)

| ID | Règle | Statut | Niv. |
|---|---|---|---|
| NAV-01 | **Barre du haut** (mobile) : logo « SpotShare » à gauche ; à droite **+** (créer un post), ♥ notifications avec la pastille NOTIF-06, avatar → profil | ⬜ | W |
| NAV-02 | **Barre du bas** : 5 onglets dans cet ordre : Accueil · Rechercher · **Immersif** (au centre, mis en avant) · Carte · Messages (pastille MSG-07) | ⬜ (aujourd'hui 4 onglets Feed, Map, Create, Profile : ⚠️ E26) | W |
| NAV-03 | Desktop et tablette (≥ 600 dp, NF-10) : barre latérale Accueil · Rechercher · Immersif · Carte · Messages · Notifications · Créer · Profil, puis en bas Paramètres et Back-office (modérateurs et admins seulement) | ⬜ | W |
| NAV-04 | Les Paramètres s'ouvrent depuis le profil (roue dentée) ; le Back-office depuis les Paramètres (ROLE-08) | ⬜ | W |
| NAV-05 | Routes v2 : `/home`, `/search`, `/immersive`, `/map`, `/messages`, `/messages/:id`, `/notifications`, `/create`, `/profile`, `/user/:uid`, `/spot/:id`, `/post/:id`, `/settings`, `/admin/**`. AUTH-19 s'applique à toutes (déconnecté → `/login`) ; AUTH-20 redirige vers `/home` | ⬜ | U |
| NAV-06 | Pastilles mises à jour en temps réel ; au-delà de 99 → « 99+ » | ⬜ proposition | W |
| NAV-07 | Aucun bouton mort : chaque bouton produit un effet visible (navigation, changement d'état, toast, feuille ou dialogue) | ⬜ (`BRIEF.md`) | W |

---

## 4. Contraintes non fonctionnelles (notées)

| ID | Contrainte (sujet) | État | Comment vérifier |
|---|---|---|---|
| NF-01 | Aucun `build()` de plus de **80 lignes**. Au-delà, extraire des `StatelessWidget` | ✅ sur le code actuel (le plus long, `register_form.dart:44-96`, fait 53 lignes) | Script CI qui compte les lignes de chaque méthode `build(` (analyse des accolades), plus revue de PR |
| NF-02 | Constructeurs `const` partout où c'est possible | 🟡 | `flutter_lints` 6 n'active plus `prefer_const_constructors`. Ajouter `prefer_const_constructors`, `prefer_const_literals_to_create_immutables` et `prefer_const_declarations` dans `analysis_options.yaml`, puis exiger 0 lint avec `flutter analyze` |
| NF-03 | Aucun `setState` global et rebuilds chirurgicaux | ✅ à ce jour (`setState` absent de `lib/`) | `grep -rn "setState(" app/lib` doit rester vide, plus les tests de compteurs de rebuild (FEED-04, PREF-09) |
| NF-04 | États asynchrones explicites (`AsyncValue` ou classes scellées Initial/Loading/Data/Error) | ✅ auth (`auth_controller.dart`), `Failure` scellée | Revue de code. Les tests W vérifient les 3 rendus loading, error et data |
| NF-05 | Couches Clean Architecture : `presentation` → `domain` ← `data`. Le domaine est en Dart pur | ✅ pour auth et settings | `grep -rln "package:flutter\|firebase\|cloud_firestore" app/lib/features/*/domain` doit rester vide |
| NF-06 | Riverpod sans codegen. Les dépendances sont injectées par des providers, donc remplaçables en test | ✅ `auth_providers.dart`, `settings_providers.dart` | Tests avec `ProviderScope(overrides: ...)` |
| NF-07 | Animations **Hero** liste/carte → fiche, et `AnimatedSwitcher` pour les transitions d'état | 🟡 `AnimatedSwitcher` dans `submit_button.dart:21`. Hero ⬜ | Test W : `find.byType(Hero)` avec un tag commun sur les deux écrans (FEED-06) |
| NF-08 | `CachedNetworkImage` pour toutes les images distantes | 🟡 (PHOTO-09) | `grep -rn "Image.network\|NetworkImage(" app/lib` ne doit trouver aucun usage direct |
| NF-09 | 60/120 fps, aucun jank au défilement et sur la carte | ⬜ | `flutter run --profile` + DevTools Performance (aucune frame > 16 ms sur le défilement du flux et le pan de la carte). Option : `integration_test` avec `traceAction` |
| NF-10 | Responsive : `LayoutBuilder` ou `MediaQuery`. `NavigationBar` sous 600 dp et `NavigationRail` à partir de **600 dp** | ✅ `app_shell.dart:16,28` | Test W avec `tester.view.physicalSize` à 599 dp (NavigationBar) et à 600 dp (NavigationRail) |
| NF-11 | Material 3, thèmes clair et sombre | ✅ `app_theme.dart` (`ColorScheme.fromSeed`) | Test W : `Theme.of(context).useMaterial3 == true` et `brightness` selon PREF-04 |
| NF-12 | `SafeArea` sur chaque écran | ✅ écrans actuels | Test W ou revue : chaque `Scaffold.body` est enveloppé dans un `SafeArea` |
| NF-13 | FR et EN avec persistance du choix | ✅ PREF-05, PREF-08 | Test W : changer la langue, recréer l'app avec les mêmes `SharedPreferences` mockées, vérifier le texte FR |
| NF-14 | Fonctionne sur Android **et** iOS | 🟡 configuration présente (`google-services.json`, `GoogleService-Info.plist`) | `flutter build apk` et `flutter build ios --no-codesign` en CI. Démo sur un appareil physique |
| NF-15 | Historique en **Conventional Commits**, commits atomiques, équilibrés entre les membres | ⬜ (le dossier n'est pas encore un dépôt git) | Hook `commitlint` (`@commitlint/config-conventional`). `git shortlog -sn` pour l'équilibre |
| NF-16 | Secrets jamais commités (`.env`, `service-account.json`) | ✅ `server/.gitignore` | `git ls-files \| grep -E "\.env$\|service-account"` doit rester vide |
| NF-17 | README professionnel : captures clair et sombre, diagramme d'architecture et modèle de données, tableau de répartition des tâches, installation, variables d'environnement, choix techniques | ⬜ | Checklist à la relecture |
| NF-18 | Tests unitaires des repositories, use cases et providers. Tests widget de la carte, de la fiche et des formulaires | 🟡 (auth seulement) | Section 5 |

---

## 5. Matrice de tests

### 5.1 Tests existants (`app/test/`)

| Fichier | Tests | Règles couvertes |
|---|---|---|
| `test/features/auth/domain/auth_validators_test.dart` | email, password, confirmPassword, displayName | AUTH-01 (partiel), AUTH-02, AUTH-03, AUTH-04 |
| `test/features/auth/domain/auth_use_cases_test.dart` | SignUp trim + profil, SignIn profil au 1er login seulement, pas de profil si échec, Google garde la photo, SignOut | AUTH-07, AUTH-08, AUTH-09 (partiel), AUTH-10, AUTH-11, AUTH-12 (avatar) |
| `test/features/auth/data/auth_repository_impl_test.dart` | DTO → AppUser, authStateChanges, traduction des codes d'erreur, cancel Google, createProfileIfMissing (champs, pas de réécriture, troncature à 50) | AUTH-09, AUTH-11, AUTH-12, AUTH-13, AUTH-14 |
| `test/features/auth/presentation/login_form_test.dart` | erreurs « required », email et mot de passe invalides, traduction FR, connexion valide + profil, SnackBar en cas de mauvais mot de passe | AUTH-05, AUTH-06, AUTH-08, AUTH-16 |
| `test/core/router/auth_redirect_test.dart` | splash pendant le chargement, déconnecté → login, connecté → feed | AUTH-18, AUTH-19, AUTH-20 |
| `test/core/network/api_client_test.dart` | jeton + JSON, 204 → null, 401/403/404/422/500, ClientException | API-01, API-02, API-03, API-04 (forme liste), API-05 (ClientException) |

Aucun test serveur ni de règles Firestore n'existe. Les tests existants ne portent pas encore d'ID dans leur nom : à ajouter lors de la prochaine modification.

### 5.2 Correspondance règle → test

Statut : **E** = test existant, **P** = partiel (vecteurs à compléter), **À** = à écrire.

| Règles | Niv. | Fichier de test suggéré | Statut |
|---|---|---|---|
| AUTH-01 à AUTH-04 | U | `app/test/features/auth/domain/auth_validators_test.dart` | P (ajouter les vecteurs `'   '`, `'a b@c.fr'`, `'a@@b.fr'`, 6 espaces, 50 car.) |
| AUTH-05, AUTH-06, AUTH-16 | W | `app/test/features/auth/presentation/login_form_test.dart`, `register_form_test.dart` | E (login), À (register : AUTH-03, AUTH-04, confirmation) |
| AUTH-07 à AUTH-10 | U | `app/test/features/auth/domain/auth_use_cases_test.dart` | E |
| AUTH-09 (contrôleur : cancel → AsyncData) | U | `app/test/features/auth/presentation/auth_controller_test.dart` | À |
| AUTH-11 à AUTH-15 | U | `app/test/features/auth/data/auth_repository_impl_test.dart` | E (AUTH-15 : À) |
| AUTH-17 | W, I | `app/test/app_session_test.dart`, `app/integration_test/session_test.dart` | À |
| AUTH-18 à AUTH-21 | U | `app/test/core/router/auth_redirect_test.dart` | E (AUTH-21 : À, avec `/settings` déconnecté) |
| AUTH-22, API-01 à API-07 | U | `app/test/core/network/api_client_test.dart` | E (API-04 avec `detail` chaîne et fallback : À, timeout API-05 : À, API-06 : À, API-07 : `app/test/core/errors/failure_message_test.dart` À) |
| PROF-01 à PROF-06, PROF-09, PROF-10, SEC-01 à SEC-12, FAV-02, API-11 | R | `tests/firestore/rules.test.ts` (racine, `@firebase/rules-unit-testing` + `firebase emulators:exec`) | À |
| PROF-07, PROF-08, PROF-11, PROF-12 | U, W | `app/test/features/profile/domain/profile_validators_test.dart`, `.../presentation/profile_screen_test.dart` | À |
| SPOT-01 à SPOT-14, PHOTO-01 à PHOTO-07, NOTE-01 à NOTE-06, NOTE-08, NOTE-09, COM-01 à COM-05, GEO-09 à GEO-13, API-08 à API-10 | A | `server/tests/test_spots.py`, `test_ratings.py`, `test_comments.py`, `test_photos.py`, `test_geocode.py`, `test_auth.py`, `test_storage.py` (unitaire de `_extension`) | À |
| NOTE-07, COM-04 (atomicité réelle) | I | `server/tests/integration/test_firestore_emulator.py` (avec `FIRESTORE_EMULATOR_HOST`) | À |
| SPOT-15, SPOT-17, SPOT-18 | U, W | `app/test/features/create_spot/domain/spot_validators_test.dart`, `.../presentation/create_spot_form_test.dart` | À |
| SPOT-16 | A | `server/tests/test_spots.py::test_spot_16_*` | À (après décision) |
| NOTE-10, COM-06, COM-07 | W | `app/test/features/spot_detail/presentation/rating_bar_test.dart`, `comments_section_test.dart` | À |
| FAV-01, FAV-03, FAV-04, FAV-06 | U | `app/test/features/favorites/data/favorites_repository_impl_test.dart` (avec `fake_cloud_firestore`) | À |
| FAV-05, FEED-04 | W | `app/test/features/feed/presentation/feed_rebuild_test.dart` | À |
| PHOTO-08 à PHOTO-10 | U, W | `app/test/features/create_spot/presentation/photo_picker_test.dart`, `app/test/core/network/api_client_test.dart` | À |
| GEO-01 à GEO-05 | U | `app/test/features/map/domain/distance_test.dart`, `proximity_filter_test.dart` | À |
| GEO-06 à GEO-08 | W | `app/test/features/map/presentation/map_screen_test.dart` | À |
| FEED-01, FEED-07 | U | `app/test/features/feed/data/feed_repository_impl_test.dart` | À |
| FEED-02, FEED-03, FEED-05, FEED-06 | W | `app/test/features/feed/presentation/feed_screen_test.dart` | À |
| DET-01 à DET-04, SHARE-04 | W | `app/test/features/spot_detail/presentation/spot_detail_screen_test.dart` | À |
| OFF-03 à OFF-09, OFF-11, OFF-12 | U | `app/test/features/create_spot/data/pending_spot_sync_test.dart` | À |
| OFF-10 | W | `app/test/features/feed/presentation/pending_badge_test.dart` | À |
| OFF-01, OFF-02, OFF-07, OFF-13 | I | `app/integration_test/offline_sync_test.dart` | À |
| SHARE-01 à SHARE-03 | U, W | `app/test/features/share/share_link_test.dart`, `app/test/core/router/deep_link_test.dart` | À |
| PREF-01 à PREF-03, PREF-05, PREF-07, PREF-10 | U | `app/test/features/settings/data/settings_repository_impl_test.dart` (`SharedPreferences.setMockInitialValues`) | À |
| PREF-04, PREF-09, PREF-11, NF-13 | W | `app/test/features/settings/presentation/settings_screen_test.dart`, `app/test/app_theme_language_test.dart` | À |
| PREF-08 | U | `app/test/features/settings/presentation/settings_providers_test.dart` (nouveau `ProviderContainer` avec les mêmes prefs) | À |
| PREF-12 | U | `app/test/features/auth/presentation/auth_controller_test.dart` | À |
| PREF-13 | U | `app/test/l10n/arb_keys_test.dart` (mêmes clés dans `app_fr.arb` et `app_en.arb`) | À |
| NF-10, NF-11, NF-12 | W | `app/test/core/widgets/app_shell_test.dart` | À |

**Ajouts v2.** Les tests des règles barrées (SPOT-09, SPOT-11, SPOT-13, SPOT-14, COM-01 à COM-05, PHOTO-07, PROF-03, SEC-03, SEC-04, SEC-08, SEC-09) restent valables tant que le serveur est en v1, puis sont supprimés avec la migration.

| Règles | Niv. | Fichier de test suggéré | Statut |
|---|---|---|---|
| SPOT-20 à SPOT-23, SPOT-26, SPOT-28 | A | `server/tests/test_spots_v2.py` | À |
| SPOT-24, OFF-17 | U | `app/test/features/create_post/domain/nearby_duplicates_test.dart` (vecteurs §5.4.2) | À |
| SPOT-25 | A, U | `server/tests/test_cover.py`, `app/test/features/spot/domain/spot_cover_test.dart` | À |
| SPOT-27, DET-04, SHARE-08 | U, W | `app/test/core/router/merged_spot_redirect_test.dart` | À |
| NOTE-12 à NOTE-14 | A | `server/tests/test_ratings.py` | À |
| NOTE-11, DET-01, DET-05 à DET-09 | W | `app/test/features/spot/presentation/spot_page_test.dart`, `.../post/presentation/post_page_test.dart` | À |
| COM-08 à COM-13 | A | `server/tests/test_comments_v2.py` | À |
| FAV-07 à FAV-09 | U, W | `app/test/features/favorites/...` (comme FAV-01) | À |
| POST-01 à POST-14, POST-19 | A | `server/tests/test_posts.py`, `test_likes.py` | À |
| POST-13, POST-14 (extraction) | U | `server/tests/test_caption_parsing.py`, `app/test/features/create_post/domain/caption_parser_test.dart` | À |
| POST-15 à POST-18, POST-20 | U, W | `app/test/features/create_post/presentation/create_post_flow_test.dart`, `spot_picker_test.dart` | À |
| MEDIA-01 à MEDIA-03, MEDIA-06, MEDIA-11, MEDIA-12 | A | `server/tests/test_media.py` (fichiers de test : MP4 de 60,0 s et de 60,04 s générés par ffmpeg, WebM, MOV, GIF) | À |
| MEDIA-04, MEDIA-07, MEDIA-08, MEDIA-15 | U, W | `app/test/features/create_post/domain/media_rules_test.dart`, `.../presentation/media_picker_test.dart` | À |
| MEDIA-09, MEDIA-10 | W | `app/test/features/feed/presentation/video_autoplay_test.dart` (lecteur remplacé par un faux) | À |
| MEDIA-13, MEDIA-14 | I | `server/tests/integration/test_nginx_media.sh` (`curl` d'un fichier de 51 Mo, `Range: bytes=0-99` → 206) | À |
| MOD-01 à MOD-07 | A | `server/tests/test_suggestions.py` | À |
| MOD-08 à MOD-10, MOD-13 | A | `server/tests/test_reports.py` (vecteurs §5.4.4) | À |
| MOD-12, MOD-14, MOD-16 à MOD-18 | A | `server/tests/test_moderation.py`, `test_audit_log.py` | À |
| MOD-15, FAV-09 | A, I | `server/tests/test_merge.py` (vecteurs §5.4.3), `server/tests/integration/test_merge_emulator.py` | À |
| ROLE-01 à ROLE-07, ROLE-10, API-13 | A, U | `server/tests/test_roles.py`, `app/test/core/auth/permissions_test.dart` (`canEditSpot`, `isModerator`) | À |
| ROLE-08, BO-01 | U, W | `app/test/core/router/admin_guard_test.dart` | À |
| MSG-01 à MSG-05, MSG-09 | A | `server/tests/test_conversations.py` | À |
| MSG-06 à MSG-08 | U | `app/test/features/messages/domain/unread_test.dart` (vecteurs §5.4.5) | À |
| MSG-10, MSG-12, MSG-13, MSG-15, SHARE-06 | W | `app/test/features/messages/presentation/conversation_screen_test.dart` | À |
| NOTIF-01 à NOTIF-05, NOTIF-11 | A | `server/tests/test_notifications.py` | À |
| NOTIF-06 à NOTIF-08 | U | `app/test/features/notifications/domain/notification_grouping_test.dart` (vecteurs §5.4.6) | À |
| NOTIF-09, NOTIF-10 | W | `app/test/features/notifications/presentation/notifications_screen_test.dart` | À |
| FOLLOW-01 à FOLLOW-03, FOLLOW-07 | A | `server/tests/test_follow.py` | À |
| FOLLOW-04 à FOLLOW-06, PROF-15, PROF-16 | U, W | `app/test/features/profile/presentation/profile_v2_test.dart` | À |
| PROF-13, SEC-13 à SEC-34, API-12 | R | `tests/firestore/rules_v2.test.ts` (jetons de test avec le claim `role`) | À |
| PROF-14, PROF-17 | A | `server/tests/test_profile.py` | À |
| SEARCH-01 à SEARCH-08 | U, W | `app/test/features/search/domain/search_test.dart`, `.../presentation/search_screen_test.dart` | À |
| GEO-14 à GEO-19 | U, W | `app/test/features/map/domain/pin_radius_test.dart` (vecteurs §5.4.1), `.../presentation/map_pin_test.dart` | À |
| FEED-08 à FEED-12 | U, W | `app/test/features/feed/...` | À |
| OFF-14 à OFF-19 | U | `app/test/features/create_post/data/pending_post_sync_test.dart` | À |
| SHARE-05 à SHARE-07 | U, W | `app/test/features/share/share_link_test.dart` | À |
| BO-02 à BO-12 | A, U, W | `server/tests/test_admin_stats.py`, `app/test/features/admin/...` | À |
| NAV-01 à NAV-07 | U, W | `app/test/core/widgets/app_shell_v2_test.dart`, `app/test/core/router/routes_v2_test.dart` | À |

### 5.3 Squelette pytest (serveur)

`config.py` lit `PUBLIC_URL` dès l'import, et `firebase.py` initialise l'Admin SDK. Il faut donc préparer l'environnement **avant** d'importer `main` :

```python
# server/tests/conftest.py
import os, sys, types
from unittest.mock import MagicMock
import pytest

os.environ.setdefault("PUBLIC_URL", "https://api.test")
os.environ.setdefault("UPLOAD_DIR", "/tmp/spotshare-test-uploads")
sys.modules["firebase"] = types.SimpleNamespace(db=MagicMock())   # pas d'Admin SDK réel

from fastapi.testclient import TestClient  # noqa: E402
import main, auth  # noqa: E402

@pytest.fixture
def client():
    main.app.dependency_overrides[auth.get_current_user] = lambda: auth.CurrentUser("uid-A", "Alice", None)
    yield TestClient(main.app)
    main.app.dependency_overrides.clear()
```

Les repositories (`spot_repository.create/find_by_id/delete/rate`, `comment_repository.*`) sont remplacés par des faux en mémoire avec `monkeypatch.setattr`. Pour API-08, on ne fait pas d'override et on remplace `auth.firebase_auth.verify_id_token` par une fonction qui lève une exception. Pour GEO-11 et GEO-12, on remplace `httpx.get` par une fonction qui lève `httpx.ConnectError` ou retourne un 500.

Pour la v2, `CurrentUser` porte aussi `role` (claim) : les tests de rôle remplacent `get_current_user` par `lambda: CurrentUser("uid-M", "Léa", None, role="moderator")`. Le statut `suspended` est lu par un faux `user_repository.find_status`.

### 5.4 Vecteurs de test v2

Toutes les distances sont calculées par Haversine (R = 6371 km, comme `distanceKm`, `data.js:203-208`) à partir des coordonnées de `data.js:57-70`, avec Python, puis arrondies.

#### 5.4.1 Repère de carte (GEO-15, GEO-16)

Repère posé en **(48.8700, 2.3700)**. Distances exactes :

| Rang | Spot | Distance (km) |
|---|---|---|
| 1 | s6 Canal Saint-Martin | 0.3822 |
| 2 | s7 Ten Belles | 0.4160 |
| 3 | s3 Rue Dénoyez | 0.5674 |
| 4 | s10 Place de la République | 0.5709 |
| 5 | s1 Rooftop du Perchoir | 0.8983 |
| 6 | s12 Marché des Enfants Rouges | **1.0050** |
| 7 | s2 Café Loustic | 1.1616 |
| 8 | s4 Parc des Buttes-Chaumont | 1.5314 |
| 9 | s8 Sacré-Cœur, marches ouest | 2.7052 |
| 10 | s5 Le Train Bleu | 2.8727 |
| 11 | s9 Jardin du Luxembourg | 3.5723 |
| 12 | s11 Pont Alexandre III | 4.1808 |

| Rayon | Spots retournés (dans l'ordre) | Posts visibles retournés |
|---|---|---|
| 100 m (minimum) | aucun → état vide « Aucun spot dans ce rayon » | — |
| 500 m | s6, s7 | p6, p16 ; p7 |
| **1 km** | **s6, s7, s3, s10, s1 (5)** ; s12 exclu (1.0050 > 1) | p6, p16 ; p7 ; p11, p3 ; p10 ; p12, p1 → **8 posts** |
| 1.01 km | les 5 précédents + s12 (6) | + p14 |
| 2 km | + s12, s2, s4 (8) | s2 ne montre que p2 (p17 masqué) ; s4 : p4, p15 |
| 5 km | les 12 | 16 (tous sauf p17) |
| 10 km (maximum) | les 12 | 16 |
| 50 m (hors bornes) | ramené à 100 m (GEO-15) | — |

Si s10 a été fusionné dans s6 (§5.4.3), le rayon 1 km donne s6 (avec p6, p16, p10), s7, s3, s1 : **4 spots, 8 posts**.

#### 5.4.2 Anti-doublon à 50 m (SPOT-24)

s6 (48.8710, 2.3650) et s7 (48.8722, 2.3654) sont à **136,6 m** l'un de l'autre : ce ne sont pas des doublons entre eux.

| Position du nouveau spot | Distance aux spots proches | Avertissement attendu |
|---|---|---|
| (48.8725, 2.3657) | s7 : **39,9 m** | oui : s7 |
| (48.8714, 2.3651) | s6 : **45,1 m** ; s7 : 91,6 m | oui : s6 seulement |
| (48.8718, 2.3652) | s7 : **46,8 m** ; s6 : 90,2 m | oui : s7 seulement |
| (48.87145, 2.3650) | s6 : **50,04 m** | **non** (juste au-delà de 50 m) |
| (48.8716, 2.3652) | s6 : 68,3 m ; s7 : 68,3 m | non |
| (48.8740, 2.3660) | aucun spot à moins de 120 m | non |
| (48.8674, 2.3636) = `USER_POSITION` | s10 : **42,8 m** | oui : s10 |
| exactement 50,000 m d'un spot (vecteur synthétique) | 50 m | **oui** (borne incluse) |

#### 5.4.3 Fusion de s10 dans s6 (MOD-15)

s10 (Place de la République) est signalé comme doublon (r3, `data.js:173`). s6 (Canal Saint-Martin) est le spot le plus proche (403 m) ; ce vecteur prend s6 comme spot conservé.

| Donnée | s6 avant | s10 avant | s6 après | s10 après |
|---|---|---|---|---|
| Posts | p6, p16 | p10 | p6, p16, **p10** (`p10.spotId = s6`) | aucun |
| `postCount` | 2 | 1 | **3** | — |
| `ratingCount` | 158 | 58 | **216** | — |
| `ratingSum` | 727 | 244 | **971** | — |
| `ratingAverage` | 4.6 (4.601…) | 4.2 (4.206…) | **4.5** (971 / 216 = 4.495…) | — |
| Couverture | p6 (980 J'aime) → poster `canal1` | p10 → `invader1` | **p6 → poster `canal1`** (980 > 430 > 199) | — |
| `status` | active | active | active | **merged**, `mergedInto = s6` |
| Signalement r3 | — | open | — | **resolved**, notification `report_resolved` à nina |
| Journal | — | — | ligne `merge_spots`, `{into: "s6", movedPosts: 1}` | — |

Variante avec un utilisateur X qui avait noté s6 = 4 **et** s10 = 2 (déjà compté dans les sommes ci-dessus) : la note de la cible (4) est gardée, celle de la source est abandonnée → `ratingCount = 215`, `ratingSum = 969`, `ratingAverage = 4.5` (4.507…).

Favoris : un utilisateur qui avait s10 seulement a désormais s6 ; un utilisateur qui avait s10 **et** s6 n'a qu'un favori s6. `likeCount` et `commentCount` des posts ne changent pas. Une seconde exécution de la même fusion → 409 (la source est déjà `merged`).

Fusions refusées : s10 dans s10 → 422 ; s10 dans un spot `merged` → 409 ; id inconnu → 404 ; appelée par un `user` → 403.

#### 5.4.4 Signalements et masquage automatique (MOD-09, MOD-10, MOD-13)

Seuil `autoHideThreshold = 3`. Post p14 (s12, auteur sarah, 610 J'aime ; s12 a `postCount = 1`) :

| # | Action | Signaleurs distincts ouverts | p14 | s12 `postCount` / couverture |
|---|---|---|---|---|
| 1 | tom signale (spam) | 1 | visible | 1 / `market1` |
| 2 | tom signale encore → **200** | 1 | visible | 1 |
| 3 | nina signale | 2 | visible | 1 |
| 4 | yanis signale → `"autoHidden": true` | **3** | **masqué** (`hiddenBy = "auto"`), journal `auto_hide_post` par `system` | **0 / null** |
| 5 | lea (modératrice) réaffiche | 0 (les 3 passent à `dismissed`) | visible, journal `unhide_post` | 1 / `market1` |
| 6 | me signale | **1** (seuls les signalements après le réaffichage comptent) | visible | 1 |

Autres cas : sarah signale son propre post → 422 ; seuil réglé à 0 → aucun masquage automatique ; p17 (déjà masqué par a4) avec r1 et r2 ouverts : un 3e signaleur ne change rien au masquage, mais le signalement est enregistré.

#### 5.4.5 Messagerie : non lus et « Vu » (MSG-07, MSG-08)

Pour `me`, d'après `data.js:124-143` :

| Conversation | `lastReadAt[me]` | Messages non lus | « Vu » sous mon dernier message |
|---|---|---|---|
| m1 (lea) | 12-10 09:00 | x4 (lea, 09:10) → **1** | x3 (09:00), lea a lu à 09:10 → **Vu** |
| m2 (yanis) | 12-09 20:00 | x6 (20:10), x7 (12-10 08:00) → **2** | x5 (12-09 19:55), yanis a lu le 12-10 à 08:00 → **Vu** |
| m3 (groupe « Brunch du dimanche 🥐 ») | 12-08 12:00 | x11 (12-10 10:00) → **1** (x8, x9, x10 sont avant 12:00) | aucun message de `me` |
| m4 (nina) | 12-01 12:00 | x13 est de `me` → **0** | x13 (12:00), nina a lu à 12:00 → **Vu** (borne incluse) |

Pastille de l'onglet Messages = **3** conversations non lues (4 messages non lus au total).

#### 5.4.6 Notifications (NOTIF-06, NOTIF-08)

Pastille = **3** (n1, n2, n3). Après « Tout marquer comme lu » → 0. Groupes avec « maintenant » = jeudi 2026-12-10 12:00 Europe/Paris : Aujourd'hui = n1, n2, n3 ; Cette semaine = n4, n5, n6, n7 ; Plus tôt = n8.

#### 5.4.7 Médias (MEDIA-02, MEDIA-03, MEDIA-07, POST-03)

| Entrée | Attendu |
|---|---|
| 1 image | 201 |
| 10 médias (7 images + 3 vidéos) | 201 |
| 0 média / 11 médias | 422 / 422 |
| Image de 5 242 880 / 5 242 881 octets | 201 / 413 |
| Vidéo de 52 428 800 / 52 428 801 octets | 201 / 413 |
| Vidéo MP4 de 60,0 s / 60,04 s | 201 / 422 (et refus côté client avant l'envoi) |
| Fichier avec `ftyp` à l'octet 4 (MP4) / `1A 45 DF A3` + DocType `webm` | `.mp4` / `.webm` |
| QuickTime (`ftypqt  `), Matroska non WebM, GIF | 415 (proposition, voir §8.2 pour le `.mov` d'iOS) |
| Média d'un autre utilisateur dans `POST /posts` | 403 |

#### 5.4.8 Couverture (SPOT-25)

s1 : p1 (842) > p12 (512) → `roof1`. s3 : p3 (1520, vidéo) > p11 (702) → poster `graff1` ; si p3 est masqué → `graff2` (p11). s2 : p17 est masqué, donc p2 → `coffee1`. s4 : p4 (2304) → `park1`. Un spot sans post visible → `null`.

---

## 6. Scénarios de non-régression end-to-end

Niveau **I**. Chaque scénario s'exécute sur un appareil ou un émulateur, avec les émulateurs Firebase et une API locale (`--dart-define=API_URL=...`).

| # | Scénario | Given | When | Then | Règles |
|---|---|---|---|---|---|
| E2E-01 | ~~Inscription → création de spot avec photo → flux~~ — remplacé par E2E-13 | | | | |
| E2E-02 | Deux connexions, un seul profil | Le profil d'Alice existe avec `bio = 'x'` | Alice se déconnecte puis se reconnecte avec la langue EN | Le profil est inchangé (`bio = 'x'`, langue d'origine) et l'utilisateur est redirigé vers `/feed` | AUTH-10, AUTH-11, AUTH-20 |
| E2E-03 | Noter deux fois | Le spot S n'a aucune note | A note 4, B note 5, puis A change pour 2 | Les réponses successives sont 4.0, 4.5 puis 3.5. `ratingCount = 2` à la fin, et un seul document `ratings/A` | NOTE-03 à NOTE-06 |
| E2E-04 | ~~Commenter puis supprimer (commentaire sur un spot)~~ — remplacé par E2E-21 | | | | |
| E2E-05 | ~~Création hors-ligne d'un spot puis reconnexion~~ — remplacé par E2E-14 | | | | |
| E2E-06 | Réponse perdue, renvoi idempotent | La réponse 201 de `POST /spots` est perdue (coupure simulée) | La synchronisation renvoie le spot | L'API répond 200, l'élément sort de la file et `spots` ne contient qu'un document avec cet id | SPOT-12, OFF-06, OFF-08 |
| E2E-07 | ~~Suppression en cascade d'un spot avec ses photos~~ — remplacé par E2E-22 | | | | |
| E2E-08 | Thème et langue persistés | Préférences par défaut | L'utilisateur choisit Sombre et English, puis tue et relance l'app | L'app redémarre en sombre et en anglais, sans flash. Choisir « Système » suit ensuite l'OS | PREF-01, PREF-04, PREF-05, PREF-08 |
| E2E-09 | Session persistée et redirections | Alice connectée | L'app est relancée, puis Alice se déconnecte depuis le profil, puis tente d'ouvrir `/settings` | Elle arrive sur `/feed` sans se reconnecter. Après la déconnexion → `/login`. `/settings` → `/login` | AUTH-17, AUTH-19, AUTH-20 |
| E2E-10 | Photo refusée | Un fichier GIF, puis un JPEG de 5 242 881 octets | L'utilisateur tente de les joindre | 415 puis 413, avec un message traduit. Aucun spot n'est créé | PHOTO-02, PHOTO-03, PHOTO-10 |
| E2E-11 | Carte et proximité | La position est simulée sur République et les 12 spots de la maquette sont chargés | Rayon de 1 km, puis de 3 km | La liste contient 5 spots (s10, s6, s12, s7, s2, dans cet ordre), puis 10 spots (s9 et s11 exclus). Les clusters totalisent le nombre de spots filtrés | GEO-01, GEO-03, GEO-04, GEO-06 |
| E2E-12 | J'aime et signet sans rebuild global | L'Accueil affiche le post P du spot S | Tap sur J'aime, puis sur le signet, puis à nouveau sur les deux | `posts/P/likes/{uid}` est créé puis supprimé (`likeCount` +1 puis −1) ; `users/{uid}/favorites/S` est créé puis supprimé. Seuls les boutons sont reconstruits (compteurs FEED-04) | POST-09, FAV-03, FAV-07, FEED-04 |
| E2E-13 | Post avec vidéo sur un nouveau spot, avec avertissement de doublon | Alice connectée, position simulée en (48.8725, 2.3657) ; une vidéo de 20 s et une photo dans la galerie ; puis une vidéo de 75 s | Elle tente d'ajouter la vidéo de 75 s ; puis choisit la vidéo de 20 s et la photo, annote la photo, choisit « Créer un nouveau spot » (« Ten Belles bis », `cafe`), voit l'avertissement, l'ignore et publie avec la légende « Pause café #coffee » | La vidéo de 75 s est refusée sans appel réseau. « Ce spot existe peut-être déjà » affiche **Ten Belles (39,9 m)**. Ensuite : 3 `POST /media` (vidéo, poster, photo) → 201, `POST /spots` → 201, `POST /posts` → 201. Le post est en tête de l'Accueil et démarre sans le son ; le nouveau spot a `postCount = 1` et une couverture = poster de la vidéo | MEDIA-03, MEDIA-04, MEDIA-08, MEDIA-09, SPOT-24, SPOT-25, POST-01 à POST-06, POST-14, POST-17 |
| E2E-14 | Post hors-ligne sur un nouveau spot puis reconnexion | Mode avion, Alice connectée | Elle crée un post (2 photos, nouveau spot), ferme l'app, la rouvre, puis réactive le réseau | Le post s'affiche avec « En attente de synchro », même après la réouverture. Au retour du réseau : 2 `POST /media`, puis `POST /spots` et `POST /posts` avec les mêmes UUID ; le badge disparaît ; un seul spot et un seul post dans Firestore. Coupure simulée après `POST /spots` : la reprise renvoie `POST /spots` → 200, puis `POST /posts` → 201 | OFF-04, OFF-07, OFF-10, OFF-11, OFF-14 à OFF-16, SPOT-12 |
| E2E-15 | Proposition de modification approuvée puis refusée | tom (`user`) sur la page de s2 (créé par sarah) ; lea est modératrice | tom voit « Proposer une modification » (pas « Modifier ») et propose l'adresse « 40 Rue Chapon, 75003 Paris (entrée cour) » avec une raison. lea approuve. tom propose ensuite le titre « PROMO » ; lea refuse avec le motif « Hors sujet » | Après l'approbation : l'adresse de s2 a changé, la proposition est `approved`, tom reçoit `edit_approved`, le journal a `approve_edit`. Après le refus : le titre est inchangé, tom reçoit `edit_rejected` avec le motif, le journal a `reject_edit`. sarah, elle, voit « Modifier » et son `PATCH` direct → 200 | ROLE-03, DET-06, MOD-01 à MOD-05, MOD-16, SPOT-21, NOTIF-04 |
| E2E-16 | Signalement → masquage automatique → réaffichage | Seuil 3 ; post p14 visible sur s12 | tom, nina et yanis signalent p14 (spam). lea ouvre le back-office et réaffiche p14 | Après le 3e signalement, p14 disparaît de l'Accueil, de la page de s12 et de la recherche pour tous sauf sarah (badge « Masqué ») et les modérateurs ; s12 a `postCount = 0` et pas de couverture ; le journal a `auto_hide_post` par `system`. Dans le back-office, p14 apparaît avec « 3 signalements ». Après le réaffichage : p14 visible, `postCount = 1`, 3 signalements `dismissed`, journal `unhide_post`, notification `report_resolved` aux 3 signaleurs | MOD-09, MOD-10, MOD-12, MOD-13, POST-12, SPOT-25, SPOT-26, BO-06, BO-10 |
| E2E-17 | Fusion de spots | Données de la maquette ; r3 signale s10 comme doublon ; B a s10 en favori | lea fusionne s10 dans s6 depuis le back-office, puis on ouvre `/spot/s10` et les Signets de B | Les vecteurs de §5.4.3 sont vérifiés dans Firestore (s6 : `postCount = 3`, `ratingCount = 216`, `ratingAverage = 4.5`). `/spot/s10` redirige vers `/spot/s6`, qui montre p10 dans sa grille. Le favori de B pointe vers s6. r3 est résolu ; journal `merge_spots` | MOD-15, SPOT-27, FAV-09, DET-05 |
| E2E-18 | Recherche par repère de carte | Carte ouverte, les 12 spots chargés | Appui long en (48.8700, 2.3700), rayon 1 km, puis 1,01 km, puis 100 m | 1 km : s6, s7, s3, s10, s1 dans cet ordre avec 8 posts ; 1,01 km : s12 ajouté en 6e ; 100 m : état vide. « Autour de moi » ramène le repère sur la position GPS | GEO-14 à GEO-17 |
| E2E-19 | Partage d'un post dans une conversation | `me` sur l'Accueil ; conversation m1 avec lea | `me` partage p3 vers m1 ; lea ouvre m1 puis tape la carte | `POST /conversations/m1/messages` avec `{postId: "p3"}` → 201 ; m1 remonte en tête avec l'aperçu « Post partagé ». Chez lea, m1 est en gras et la pastille Messages augmente de 1 ; à l'ouverture, `lastReadAt[lea]` est mis à jour, la pastille baisse et `me` voit « Vu ». Le tap sur la carte ouvre `/post/p3` | SHARE-06, MSG-03 à MSG-10, NAV-02 |
| E2E-20 | Utilisateur suspendu bloqué | lea suspend tom depuis le back-office | tom tente de publier un post, de commenter, d'envoyer un message et de proposer une modification ; puis il lit l'Accueil | Chaque écriture → 403 `code = "suspended"` et le message « Votre compte est suspendu » ; rien n'est écrit. La lecture fonctionne et un bandeau s'affiche. Un post de tom en file hors-ligne passe à `failed`. lea ne peut pas suspendre `me` (admin) → 403. Après réactivation, tom publie → 201 | ROLE-05 à ROLE-07, MOD-14, API-14, OFF-19 |
| E2E-21 | Commenter un post puis supprimer | Le post P d'Alice a `commentCount = 0` | B commente « Top @alice ! ». C essaie de supprimer ce commentaire. Alice (auteure du post) le supprime | Après l'ajout : `commentCount = 1`, Alice reçoit `comment` (et `mention` si `alice` est son pseudo). C reçoit 403. Alice reçoit 204 et `commentCount = 0` | COM-08 à COM-12, NOTIF-04 |
| E2E-22 | Suppression d'un spot | Le spot S d'Alice a 2 posts d'Alice, 1 favori chez B ; le spot T d'Alice a aussi un post de B | Alice supprime S, puis tente de supprimer T ; lea (modératrice) supprime T | S : 204 ; ses posts, likes, commentaires, notes et fichiers n'existent plus (les URLs `/uploads/...` → 404) ; le favori de B est supprimé. T par Alice : 409. T par lea : 204, journal `delete_spot` | SPOT-22, SPOT-23, MEDIA-11, FAV-09 |

---

## 7. ⚠️ Écarts constatés

| # | Écart | Où | Impact / proposition |
|---|---|---|---|
| E1 | ~~En-tête `Authorization` absent : `HTTPBearer()` renvoie 403 avec FastAPI < 0.122~~ — **corrigé** : `requirements.txt` exige `fastapi>=0.122`, donc 401 | `requirements.txt:1` | Ajouter le test API-10 |
| E2 | `ApiClient` décode le JSON **avant** de tester le statut. Une page HTML de nginx (413 au-delà de 6 Mo, 502 si uvicorn est arrêté) lève une `FormatException` au lieu d'une `Failure` | `api_client.dart:77-79` | Erreur non traduite. Voir API-06 |
| E3 | 413, 415 et 502 deviennent un `ServerFailure(status)` générique : pas de message « photo trop lourde » ou « format » | `api_client.dart:87` | Voir PHOTO-10 |
| E4 | ~~`SpotCreate` accepte toute URL sous `/uploads/`, y compris la photo d'un autre utilisateur~~ — **corrigé en grande partie** : le nom de fichier commence par l'uid de l'auteur et `POST /spots` renvoie 403 pour une photo d'autrui. Reste : le nom n'est pas contrôlé au-delà du préfixe (`<uid>_<uuid>.(jpg\|png\|webp)`) | `storage.py:35-45`, `spots.py:19-20` | Reprendre le même contrôle pour `POST /posts` (POST-03, MEDIA-06) avec une expression régulière stricte |
| E5 | ~~`tags` : limite de 10 vérifiée avant la normalisation, pas de dédoublonnage~~ — **corrigé** (normalisation et dédoublonnage avant la limite). Reste : pas de longueur maximale par tag | `spot.py:36,41-47` | Proposition : 1 à 30 caractères par tag (§8.2) |
| E6 | `round()` de Python arrondit au pair sur le flottant : 4.25 → **4.2**, 3.25 → **3.2**, 3.75 → 3.8. Un affichage Dart `toStringAsFixed(1)` sur la somme et le compteur pourrait donner 4.3 | `spot_repository.py:49` | Décider de la règle (voir §8). Les vecteurs de NOTE-06 documentent le comportement **actuel** |
| E7 | `authorName` vaut l'**email** si le jeton n'a pas de `name`, ce qui le rend public. Il n'est pas tronqué à 50 et n'est pas mis à jour quand le profil change | `auth.py:32` | Proposition : lire `users/{uid}.displayName`, ou utiliser « Anonyme » plutôt que l'email |
| E8 | La suppression d'un spot laisse les `users/*/favorites/{spotId}` orphelins | `spot_repository.py:28-30` | v2 : nettoyage par l'API (SPOT-23, champ `spotId` dans le favori, FAV-09) et filtrage SPOT-15 en filet de sécurité |
| E9 | Création idempotente : le renvoi d'un `id` existant donne 200 **sans vérifier** que le spot appartient au même auteur | `spots.py:19-21` | Faible risque (UUID v4). Option : 409 si `authorId` diffère |
| E10 | Les 5 palettes de la maquette (sunset par défaut) n'existent pas dans l'app (seed teal unique). La clé de palette n'est pas dans les clés autorisées du profil | `app_theme.dart:5`, `firestore.rules:35` | PREF-10. Ajouter `colorTheme` aux règles s'il faut la synchroniser |
| E11 | Langue par défaut : la maquette prévoit `fr`, l'app prévoit `null` (langue du téléphone). Une langue stockée invalide n'est pas filtrée | `core.js:14`, `settings_repository_impl.dart:24` | Voir §8 et PREF-07 |
| E12 | ~~Le sujet (§2.5) assimile « favoris » et « Likes » ; la maquette a un `likeCount` séparé~~ — **tranché en v2** : J'aime sur les posts, signet sur les spots (§8.1) | `data.js:8` | — |
| E13 | Le sujet demande des **Cloud Functions**. Elles sont remplacées par l'API FastAPI (le plan Spark n'en permet pas) | `CLAUDE.md` | À justifier dans le README principal (grille §3) |
| E14 | Règles du profil : `language`, `themeMode`, `avatarUrl` et `createdAt` ne sont pas validés, et `displayName` peut être vide | `firestore.rules:34-39` | PROF-09, PROF-10 |
| E15 | `ratings/{uid}` est lisible par tout utilisateur connecté : n'importe qui voit la note de chacun | `firestore.rules:27` | Acceptable ou à restreindre (`isOwner(uid)`) : décision d'équipe |
| E16 | Le sujet (§2.4) demande l'**édition** de spot. Aucune route n'existe | `routes/spots.py` | v2 : SPOT-21 (modification directe) et MOD-01 à MOD-05 (propositions) |
| E17 | `q` de `/geocode/search` n'est pas trimé : `"   "` passe la limite de 3 caractères | `geocode.py:36` | Proposition : rejeter si `q.strip()` fait moins de 3 caractères |
| E18 | Note en mode « lax » de Pydantic : `"4"` (chaîne) et `4.0` sont acceptés comme 4 | `rating.py:6` | Option : `Field(strict=True)` |
| E19 | Courses : un spot supprimé entre la vérification et l'écriture d'un commentaire donne un 500 (`batch.update` d'un document absent). Deux suppressions simultanées du même commentaire peuvent décrémenter deux fois | `comments.py:13-15`, `comment_repository.py:29-35` | Faible. Option : transaction |
| E20 | Après connexion, la redirection mène toujours vers `/feed` : la cible d'un deep link est perdue | `app_router.dart:31-32` | SHARE-03 (paramètre `from`) |
| E21 | Un spot (v2 : un post) créé hors-ligne reçoit `createdAt` = heure de **synchronisation**, pas de capture : il passe en tête du flux au retour du réseau | `spot_repository.py:22` | Voir §8.2 |
| E22 | Troncature à 50 en unités UTF-16 (Dart `substring`) alors que les règles comptent des caractères : un emoji peut être coupé en deux | `auth_repository_impl.dart:79` | Option : tronquer par `characters` |
| E23 | Les préférences (langue, mode) ne sont écrites dans le profil qu'à sa création, et jamais synchronisées ensuite | `auth_repository_impl.dart:65` | Décider si le profil doit refléter les préférences courantes |
| E24 | **Le serveur est en v1** : le spot porte `photoUrls` et `commentCount` ; il n'existe ni `posts`, ni J'aime, ni `POST /media`, ni vidéo, ni messagerie, ni notifications, ni abonnements, ni rôles, ni signalements, ni journal d'audit | `server/entities/spot.py:37`, `server/routes/*`, `server/main.py:19-23` | Migration v2 : nouvelles entités `post.py`, `report.py`, `suggestion.py`, `conversation.py`, repositories et routes associés (contrat §3.14). Script de migration : chaque spot v1 devient un spot v2 + un post qui reprend ses `photoUrls` et ses commentaires |
| E25 | **`firestore.rules` est en v1** : pas de `posts`, de `conversations`, de `notifications` ; `users/{uid}` contrôle les clés du document **résultant** (`hasOnly`), ce qui bloquerait toute mise à jour du profil dès que l'API y écrit `role` ou `status` | `firestore.rules:18-44` | Règles v2 (§3.15, SEC-13 à SEC-34), contrôle par `diff().affectedKeys()` (PROF-13) |
| E26 | L'app a 4 onglets (Feed, Map, Create, Profile) ; la v2 en prévoit 5 (Accueil, Rechercher, Immersif, Carte, Messages), avec Créer, Notifications et Profil dans la barre du haut | `app/lib/core/widgets/app_shell.dart:61-71` | NAV-01 à NAV-05 |
| E27 | Le sujet (§2.2) exige la **notation** depuis les cartes du flux ; dans `BRIEF.md`, les actions du flux sont J'aime, commenter, partager et signet, sans note | `BRIEF.md` parcours 1 et 2, `Consignes détaillées.pdf` §2.2 | NOTE-11 : ajouter les étoiles du spot dans le flux (par exemple dans la feuille ouverte par le nom du spot) |
| E28 | Le mot « signet » désigne deux choses dans `BRIEF.md` : le favori d'un spot et le repère posé sur la carte | `BRIEF.md` parcours 1 et 5 | Dans l'interface, garder « Signet » pour le favori et dire « Repère » pour la carte (§8.2) |
| E29 | `PUBLIC_URL/uploads` est servi par `StaticFiles` d'uvicorn derrière nginx limité à 6 Mo : impossible d'envoyer une vidéo de 50 Mo, et la lecture progressive (Range) n'est pas garantie | `main.py:23`, configuration nginx (`server/README.md`) | MEDIA-13, MEDIA-14 : `client_max_body_size 51M` sur `/media`, `/uploads` servi par nginx |
| E30 | Le serveur n'a pas `ffprobe` : la durée d'une vidéo ne peut pas être vérifiée côté serveur | serveur Debian | `apt install ffmpeg` (MEDIA-03) ; à documenter dans `server/README.md` |
| E31 | `authorName` et `authorAvatarUrl` sont recopiés dans chaque post et commentaire : ils ne suivent pas les changements de profil (aggrave E7) | `auth.py:30-34` | Proposition : afficher le nom depuis `users/{authorId}` (lecture mise en cache par l'app) et ne garder la copie que comme valeur de secours |
| E32 | La maquette nomme le créateur d'un spot `createdBy`, le serveur `authorId` | `data.js:57-70`, `spot.py:61` | Garder `authorId` dans Firestore (§2.6) ; le mapper fait la correspondance |
| E33 | `data.js` arrondit la moyenne par `Math.round(x * 10) / 10` (au supérieur sur 0,05) ; le serveur utilise `round()` de Python (arrondi au pair) : 4.25 → 4.3 dans la maquette, 4.2 au serveur | `data.js:192`, `spot_repository.py:49` | Voir E6 et §8.2 |

---

## 8. Décisions prises et points à trancher

### 8.1 Décisions prises

| Date | Décision | Règles |
|---|---|---|
| 2026-12-11 | **Modèle v2** : un spot est un lieu, un post est une publication de 1 à 10 médias (photos et/ou vidéos ≤ 60 s) et une légende ≤ 2200, rattachée à exactement un spot. Créer un post = choisir un spot existant (suggestions proches triées par distance + recherche) ou créer un spot | POST-*, SPOT-20, POST-15 à POST-17 |
| 2026-12-11 | **J'aime ou favoris** (ancien point 1) : **les deux**. J'aime sur les **posts** (`likeCount`, `posts/{id}/likes/{uid}`, écrit par l'API) ; favori = **signet sur les spots** (`users/{uid}/favorites`, écrit par le client) ; note 1 à 5 sur les spots ; commentaires sur les posts | POST-09, FAV-07, NOTE-*, COM-08 |
| 2026-12-11 | **Édition de spot** (ancien point 11) : le créateur ou un modérateur/admin modifie directement ; les autres soumettent une proposition (diff champ par champ + raison), approuvée ou refusée par un modérateur, avec notification à l'auteur | SPOT-21, MOD-01 à MOD-07 |
| 2026-12-11 | **Modération** (ancien point 6, en partie) : signalements sur post, commentaire, spot ou utilisateur ; actions masquer/réafficher, supprimer un commentaire, suspendre/réactiver, fusionner des doublons, classer sans suite ; journal d'audit pour chaque action | MOD-08 à MOD-17 |
| 2026-12-11 | **Rôles** `user` / `moderator` / `admin` ; seul un admin change un rôle ; un suspendu ne publie pas, ne commente pas, n'envoie pas de message | ROLE-* |
| 2026-12-11 | **Anti-doublon** : avertissement si un spot existe à 50 m ou moins ; couverture = premier média du post le plus aimé ; `postCount` dénormalisé | SPOT-24 à SPOT-26 |
| 2026-12-11 | **Repère de carte** avec un rayon de 100 m à 10 km, résultats inclusifs triés par distance ; **recherche** Spots / Posts / Utilisateurs / Tags ; **messagerie** 1-à-1 et groupes avec « Vu » et non lus ; **notifications** à 8 types ; **abonnements** | GEO-14 à GEO-19, SEARCH-*, MSG-*, NOTIF-*, FOLLOW-* |
| 2026-12-11 | **Navigation** : barre du haut (+, notifications, avatar), onglets Accueil / Rechercher / Immersif / Carte / Messages, back-office pour les modérateurs et admins | NAV-*, BO-* |
| 2026-12-11 | **Vidéos** : lecture automatique sans le son quand elles sont visibles, bouton son ; refus au-delà de 60 s côté client **et** côté serveur | MEDIA-03, MEDIA-04, MEDIA-09 |
| 2026-12-10 | **En-tête d'auth absent** (ancien point 10) : 401, avec `fastapi>=0.122` épinglé | API-10 |
| 2026-12-10 | **Tags** (ancien point 9, en partie) : normalisés et dédoublonnés avant la limite de 10 | SPOT-08 |

Recommandations de ce document, à confirmer par l'équipe : posts dans une collection racine `posts` (§2.5) ; écritures de la messagerie par l'API (§3.20) ; rôle dans un custom claim (§2.7).

### 8.2 Décisions v2 (tranchées)

Choix faits pour garder le projet simple et démontrable. Chaque ligne peut être revue en équipe, mais elle sert de référence par défaut.

| # | Sujet | Décision |
|---|---|---|
| 1 | Langue par défaut | Langue du téléphone si FR ou EN, sinon FR. Une valeur stockée invalide est ignorée. |
| 2 | Palettes | Les 5 palettes sont implémentées, stockées en local seulement (`shared_preferences`). |
| 3 | Arrondi de la moyenne | Au dixième, demi-supérieur (`Decimal` + `ROUND_HALF_UP`), identique à `data.js`. |
| 4 | Deep links | `https://hainu.fr/spotshare/spot/<id>` et `/spotshare/post/<id>` (App Links Android). |
| 5 | Noter son propre spot | Autorisé. |
| 6 | `createdAt` hors-ligne | Heure serveur à la synchronisation. |
| 7 | Tags | 30 caractères maximum, 10 tags maximum. |
| 8 | Base locale | `drift` (SQLite typé) pour le cache et la file d'envoi. |
| 9 | Notes individuelles | Lisibles par tous les utilisateurs connectés (seule la moyenne est affichée). |
| 10 | Stockage des vidéos | Compression dans l'app en 720p (`video_compress`) avant l'envoi ; limite de 50 Mo par vidéo ; quota de 1 Go par utilisateur. |
| 11 | Formats vidéo | MP4 uniquement (y compris `.mov` converti en MP4 par la compression côté téléphone). |
| 12 | Image `poster` | Extraite sur le téléphone et envoyée comme une photo. |
| 13 | Délai de modération | 48 h, mis en avant dans le back-office au-delà. |
| 14 | Masquage automatique | 3 signaleurs distincts, pour les posts uniquement. |
| 15 | Utilisateur suspendu | Ne peut plus rien écrire (post, commentaire, message, J'aime, note, signalement, proposition). Ses posts restent visibles. Pas de durée : réactivation manuelle. |
| 16 | Supprimer un spot utilisé par d'autres | Refusé (409) ; seul un modérateur peut le faire. |
| 17 | Proposition sur une fiche modifiée entre-temps | 409 : le modérateur la refuse et l'auteur peut en reproposer une. |
| 18 | Raison d'une proposition | Obligatoire. |
| 19 | Commentaires sous son post | L'auteur du post peut supprimer les commentaires des autres. |
| 20 | Accueil | Tous les posts par date décroissante. |
| 21 | Recherche | Filtrage côté app sur les données chargées. |
| 22 | Requêtes géographiques | Charger tous les spots et filtrer avec Haversine dans l'app. |
| 23 | Rôles | Champ `role` dans `users/{uid}`, écrit par l'API seulement ; les règles le lisent avec `get()`. Pas de custom claim : pas de jeton à rafraîchir. |
| 24 | Pseudo (`handle`) | Généré à l'inscription depuis le nom, unique, modifiable dans le profil. |
| 25 | Messagerie | 1000 caractères par message, 20 personnes par groupe, on peut quitter un groupe ; les modérateurs ne lisent pas les conversations. |
| 26 | Noter depuis le flux | Rangée de 5 étoiles sous les actions de chaque post du flux (note le spot du post). |
| 27 | Vocabulaire | « Signet » = spot enregistré ; « Repère » = épingle posée sur la carte. |
| 28 | Fusion lointaine | Avertissement si les deux spots sont à plus de 200 m. |
| 29 | Back-office | Dans le même projet Flutter : écrans `/admin` réservés aux modérateurs et admins (redirection go_router selon le rôle), pensés pour desktop et tablette. `admin.html` sert de maquette. |
| 30 | Rétention | Notifications : 90 jours. Fichiers envoyés mais jamais rattachés à un post : supprimés après 24 h. |
