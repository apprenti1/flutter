# SpotShare

**SpotShare** est une application sociale Flutter de découverte et de partage de lieux (« spots ») : cafés de spécialité, points de vue, street art, restaurants insolites, parcs.
Les membres publient des photos et des vidéos courtes rattachées à un spot, les découvrent dans un fil immersif ou sur une carte, les notent, les commentent, les gardent en favoris et les partagent.

Projet de fin de module *Flutter, programmation multiplateforme*, Sujet 1 (`Consignes détaillées.pdf`). Une seule base de code pour Android, iOS, tablette, desktop et web, back-office compris.

| | |
|---|---|
| Documentation de l'API (OpenAPI) | https://hainu.fr/spotshare/api/docs |
| Maquettes HTML (mobile, desktop, back-office) | https://hainu.fr/spotshare/maquette/ |
| Vidéos de démonstration | https://hainu.fr/spotshare/captures/ |
| Règles métier (identifiants `POST-03`, `MOD-15`…) | [`../docs/README.md`](../docs/README.md) |

## Sommaire

1. [Présentation et fonctionnalités](#1-présentation-et-fonctionnalités)
2. [Captures d'écran (clair et sombre)](#2-captures-décran-clair-et-sombre)
3. [Architecture](#3-architecture)
4. [Modèle de données](#4-modèle-de-données)
5. [Répartition des tâches](#5-répartition-des-tâches)
6. [Installation et build](#6-installation-et-build)
7. [Variables d'environnement et secrets](#7-variables-denvironnement-et-secrets)
8. [Choix techniques et paquets](#8-choix-techniques-et-paquets)
9. [Conformité au barème](#9-conformité-au-barème)

---

## 1. Présentation et fonctionnalités

Les fonctionnalités suivent les six axes du sujet.

| Axe | Ce que fait l'app |
|---|---|
| **2.1 Authentification et profil** | Inscription et connexion par e-mail + mot de passe ou **Google (OAuth)**, session persistée par Firebase Auth. Profil : avatar, pseudo unique, bio, préférences (thème, palette, langue). Tableau de bord : onglets *Posts*, *Spots créés*, *Signets* (favoris), compteurs abonnés/abonnements. |
| **2.2 Fil immersif et carte** | Fil d'accueil (cartes de post, filtres par catégorie, carrousel photo/vidéo, double-tap J'aime, note 5 étoiles, commentaires, signet, partage). Onglet **Immersif** plein écran vertical façon TikTok (snap, lecture auto muette, actions à droite). **Carte** OpenStreetMap avec **clustering**, « Autour de moi », rayon 100 m à 10 km avec cercle, repère posé à l'appui long, liste des spots et posts dans le rayon, filtres. |
| **2.3 Fiche Spot** | Couverture, titre, description, catégorie, adresse, mini-carte et itinéraire, note moyenne + répartition, « Votre note », tags, grille des posts, galerie avec swipe et **zoom plein écran** (lightbox), « Publier ici », proposer une modification, signaler. |
| **2.4 Création** | Assistant en 4 étapes : médias (caméra, galerie, vidéo ≤ 60 s, 10 max, ordre réglable), **annotation par dessin** sur la photo, choix du spot (proches triés par distance, ou nouveau spot par **GPS ou recherche d'adresse**, anti-doublon 50 m), légende avec **validation en temps réel**. |
| **2.5 Social et partage** | J'aime, favoris, commentaires, abonnements, mentions `@pseudo` et `#hashtags`, **deep links** `https://hainu.fr/spotshare/spot/<id>` et `/post/<id>`, **share sheet natif**, partage dans une conversation. Messagerie 1-à-1 et de groupe (temps réel, « Vu », cartes de spot/post). Notifications groupées. |
| **2.6 Hors ligne** | Cache Firestore illimité (lecture des spots et posts déjà vus), images en cache disque, **file d'envoi drift** : un post créé hors ligne (photos comprises) est stocké localement et envoyé **automatiquement** au retour du réseau, même app fermée (`workmanager`). Badge « En attente de synchro ». Simulation du mode hors ligne dans les Paramètres pour la démo. |

En plus du sujet :

- **Back-office** (`/admin`, réservé aux rôles `moderator` et `admin`) : tableau de bord (indicateurs, activité sur 14 jours, top spots), propositions de modification (diff, approuver/refuser), signalements groupés (masquer, supprimer, suspendre, fusionner deux spots), tables des spots, posts et utilisateurs, journal d'audit, réglage du masquage automatique.
- **Notifications push FCM** (premier plan, arrière-plan, app fermée) qui ouvrent la bonne page au toucher, envoyées par l'API à chaque J'aime, commentaire, abonnement, note, mention et message.
- **Widget Android** d'écran d'accueil : messages non lus, notifications non lues, dernier texte, bouton « Publier ».
- **Tâches de fond** : synchronisation de la file hors ligne toutes les 15 min et dès le retour du réseau, notification « Votre post a été publié ».
- 5 palettes de couleurs, modes Système/Clair/Sombre, FR/EN persistés.

Détail de l'intégration système : [`docs/PUSH_WIDGETS.md`](docs/PUSH_WIDGETS.md).

---

## 2. Captures d'écran (clair et sombre)

Prises sur la version web de l'app, branchée sur les émulateurs Firebase et les données de démo (`server/scripts/seed.py`). Fichiers dans [`docs/screenshots/`](docs/screenshots/).

### Mobile (390 × 844)

| Écran | Clair | Sombre |
|---|---|---|
| Fil d'accueil | <img src="docs/screenshots/mobile-feed-light.png" width="220"> | <img src="docs/screenshots/mobile-feed-dark.png" width="220"> |
| Immersif | <img src="docs/screenshots/mobile-immersive-light.png" width="220"> | <img src="docs/screenshots/mobile-immersive-dark.png" width="220"> |
| Détail d'un post | <img src="docs/screenshots/mobile-post-light.png" width="220"> | <img src="docs/screenshots/mobile-post-dark.png" width="220"> |
| Fiche Spot | <img src="docs/screenshots/mobile-spot-light.png" width="220"> | <img src="docs/screenshots/mobile-spot-dark.png" width="220"> |
| Carte et clusters | <img src="docs/screenshots/mobile-map-light.png" width="220"> | <img src="docs/screenshots/mobile-map-dark.png" width="220"> |
| Création (étape 1, médias) | <img src="docs/screenshots/mobile-create-light.png" width="220"> | <img src="docs/screenshots/mobile-create-dark.png" width="220"> |
| Recherche / Explorer | <img src="docs/screenshots/mobile-search-light.png" width="220"> | <img src="docs/screenshots/mobile-search-dark.png" width="220"> |
| Profil (tableau de bord) | <img src="docs/screenshots/mobile-profile-light.png" width="220"> | <img src="docs/screenshots/mobile-profile-dark.png" width="220"> |
| Messages | <img src="docs/screenshots/mobile-messages-light.png" width="220"> | <img src="docs/screenshots/mobile-messages-dark.png" width="220"> |
| Conversation | <img src="docs/screenshots/mobile-conversation-light.png" width="220"> | <img src="docs/screenshots/mobile-conversation-dark.png" width="220"> |
| Notifications | <img src="docs/screenshots/mobile-notifications-light.png" width="220"> | <img src="docs/screenshots/mobile-notifications-dark.png" width="220"> |
| Paramètres | <img src="docs/screenshots/mobile-settings-light.png" width="220"> | <img src="docs/screenshots/mobile-settings-dark.png" width="220"> |

### Tablette (820 × 1180)

| Écran | Clair | Sombre |
|---|---|---|
| Fil d'accueil | <img src="docs/screenshots/tablet-feed-light.png" width="300"> | <img src="docs/screenshots/tablet-feed-dark.png" width="300"> |
| Carte | <img src="docs/screenshots/tablet-map-light.png" width="300"> | <img src="docs/screenshots/tablet-map-dark.png" width="300"> |

### Desktop (1440 × 900)

| Écran | Clair | Sombre |
|---|---|---|
| Fil d'accueil | <img src="docs/screenshots/desktop-feed-light.png" width="400"> | <img src="docs/screenshots/desktop-feed-dark.png" width="400"> |
| Détail d'un post | <img src="docs/screenshots/desktop-post-light.png" width="400"> | <img src="docs/screenshots/desktop-post-dark.png" width="400"> |
| Fiche Spot | <img src="docs/screenshots/desktop-spot-light.png" width="400"> | <img src="docs/screenshots/desktop-spot-dark.png" width="400"> |
| Carte | <img src="docs/screenshots/desktop-map-light.png" width="400"> | <img src="docs/screenshots/desktop-map-dark.png" width="400"> |
| Création | <img src="docs/screenshots/desktop-create-light.png" width="400"> | <img src="docs/screenshots/desktop-create-dark.png" width="400"> |
| Recherche | <img src="docs/screenshots/desktop-search-light.png" width="400"> | <img src="docs/screenshots/desktop-search-dark.png" width="400"> |
| Profil | <img src="docs/screenshots/desktop-profile-light.png" width="400"> | <img src="docs/screenshots/desktop-profile-dark.png" width="400"> |
| Messages (deux volets) | <img src="docs/screenshots/desktop-messages-light.png" width="400"> | <img src="docs/screenshots/desktop-messages-dark.png" width="400"> |
| Paramètres | <img src="docs/screenshots/desktop-settings-light.png" width="400"> | <img src="docs/screenshots/desktop-settings-dark.png" width="400"> |
| Back-office : tableau de bord | <img src="docs/screenshots/desktop-admin-dashboard-light.png" width="400"> | <img src="docs/screenshots/desktop-admin-dashboard-dark.png" width="400"> |
| Back-office : signalements | <img src="docs/screenshots/desktop-admin-reports-light.png" width="400"> | <img src="docs/screenshots/desktop-admin-reports-dark.png" width="400"> |

Autres captures de recette (parcours complets, modales, états d'erreur) : [`docs/qa/`](docs/qa/).

---

## 3. Architecture

### 3.1 Vue d'ensemble

```mermaid
flowchart TB
  subgraph APP["App Flutter (Android · iOS · web · desktop)"]
    direction TB
    subgraph P["Presentation : lib/features/*/presentation"]
      W["Widgets (StatelessWidget, const)"]
      N["Riverpod : Provider, StreamProvider.family,<br/>Notifier, AsyncNotifier → AsyncValue"]
    end
    subgraph D["Domain : lib/domain"]
      E["Entités immuables<br/>(Spot, Post, AppUser…)"]
      U["Use cases purs<br/>(Haversine, anti-doublon 50 m, validateurs)"]
      RI["Interfaces de repositories"]
    end
    subgraph DA["Data : lib/data"]
      RImpl["Repositories *_impl"]
      DTO["DTO + mappers (camelCase)"]
    end
    subgraph C["Core : lib/core"]
      API["ApiClient (http + jeton Firebase)"]
      OFF["drift : file d'envoi hors ligne<br/>+ SyncService + connectivity_plus"]
      SYS["FCM + notifications locales<br/>workmanager · home_widget"]
    end
    W --> N --> RI
    N --> U
    RImpl -. implémente .-> RI
    RImpl --> DTO
    RImpl --> API
    RImpl --> OFF
  end

  subgraph FB["Firebase (forfait Spark, gratuit)"]
    AUTH["Firebase Auth<br/>e-mail + Google OAuth"]
    FS[("Cloud Firestore<br/>temps réel + cache hors ligne<br/>règles par rôle")]
    FCM["Cloud Messaging"]
  end

  subgraph SRV["API FastAPI auto-hébergée : https://hainu.fr/spotshare/api"]
    R["routes/ (contrôleurs)"] --> REPO["repositories/ (Admin SDK)"]
    R --> ENT["entities/ (Pydantic, validation)"]
    R --> MEDIA["uploads/ (photos, vidéos)"]
    R --> GEO["/geocode → Geoapify<br/>(clé cachée côté serveur)"]
    R --> PUSH["push.py → FCM"]
  end

  RImpl -- "lectures directes, temps réel" --> FS
  RImpl -- "connexion, jeton JWT" --> AUTH
  API -- "écritures (Bearer ID token)" --> R
  REPO -- "transactions, batchs" --> FS
  R -- "vérifie le jeton" --> AUTH
  PUSH --> FCM --> SYS
  APP -- "tuiles sans clé" --> OSM["OpenStreetMap"]
```

### 3.2 Les couches

| Couche | Dossier | Contenu | Règle |
|---|---|---|---|
| Presentation | `lib/features/<zone>/presentation/{screens,widgets,providers}` | écrans, widgets, notifiers Riverpod | ne parle qu'aux providers ; tout état asynchrone est un `AsyncValue` ou une classe scellée |
| Domain | `lib/domain/{entities,repositories,usecases}` | entités à égalité par valeur, interfaces de repositories, règles pures | aucun import Firebase ni Flutter UI |
| Data | `lib/data/{dtos,datasources,repositories}` + `providers.dart` | DTO `fromFirestore`/`toJson`, chemins Firestore, implémentations | point d'injection unique : `lib/data/providers.dart` (remplacé par `overrideWithValue` dans les tests) |
| Core | `lib/core/` | API, erreurs (`Failure` scellée), thèmes, l10n, routeur, mise en page adaptative, hors ligne, push, widget | technique, sans métier |

Le flux d'une action : widget → `ref.read(xRepositoryProvider)` → `XRepositoryImpl` → `ApiClient` (écriture) → API → Firestore → `StreamProvider` (lecture temps réel) → seul le widget qui écoute se reconstruit.

### 3.3 Pourquoi une API FastAPI à la place des Cloud Functions

Le sujet demande des **Cloud Functions** pour deux choses : exécuter la **logique métier critique côté serveur** et **masquer les clés d'API** (notamment la clé cartographique).
Les Cloud Functions exigent le forfait **Blaze**, donc une carte bancaire. Le projet reste sur le forfait gratuit **Spark** et remplace les Cloud Functions par une API **FastAPI** auto-hébergée sur un serveur Debian (`https://hainu.fr/spotshare/api`, systemd + nginx + HTTPS). Elle joue exactement le même rôle :

| Attendu du sujet (Cloud Functions) | Équivalent dans SpotShare |
|---|---|
| Logique serveur critique | Toutes les écritures sensibles passent par l'API avec l'**Admin SDK** : moyenne des notes recalculée dans une **transaction**, compteurs dénormalisés (J'aime, commentaires, posts, abonnés) en **batch**, unicité du pseudo, masquage automatique après N signalements, fusion de spots, rôles et suspension, journal d'audit. Les règles Firestore **interdisent** ces écritures au client. |
| Déclencheurs (`onCreate`…) | L'API crée la notification puis envoie le push FCM dans la même requête (`server/repositories/notification_repository.py`, `server/push.py`). |
| Masquage des clés d'API | La clé **Geoapify** (géocodage) est dans le `.env` du serveur ; l'app appelle `/geocode/search` et `/geocode/reverse`. Les tuiles OpenStreetMap n'ont pas de clé. Aucune clé secrète n'est dans le code Flutter. |
| Authentification des appels | `server/auth.py` vérifie le jeton d'identité Firebase (`Authorization: Bearer <ID token>`) à chaque requête. |
| Stockage des fichiers (Cloud Storage, payant aussi) | `POST /media` enregistre l'image ou la vidéo sur le serveur et renvoie une URL `…/uploads/` ; l'API refuse les URLs de médias qui n'y sont pas hébergées. |

Les **lectures** restent directes sur Firestore : temps réel et cache hors ligne du SDK, sans passer par l'API.

---

## 4. Modèle de données

### 4.1 Diagramme des entités (`lib/domain/entities/`)

```mermaid
classDiagram
  direction LR
  class AppUser {
    uid
    displayName
    handle
    bio
    avatarUrl
    language
    themeMode
    role : user|moderator|admin
    status : active|suspended
    postCount, spotCount
    followerCount, followingCount
  }
  class Spot {
    id
    title
    description
    category
    address
    location : GeoPosition
    tags : List~String~
    authorId, authorName
    ratingCount, ratingSum, ratingAverage
    ratingHistogram : Map
    postCount
    coverUrl, coverPostId
    status : active|merged
    mergedInto
  }
  class Post {
    id
    spotId
    authorId, authorName
    media : List~Media~
    caption
    hashtags, mentions
    likeCount, commentCount
    hidden, hiddenBy, hiddenAt
    pendingSync
  }
  class Media {
    type : image|video
    url
    posterUrl
    durationSec
    width, height
  }
  class Comment {
    id, postId
    text
    authorId, authorName
    mentions
  }
  class Like { postId, uid, createdAt }
  class Rating { uid, value 1..5, createdAt }
  class Favorite { spotId, createdAt }
  class Follow { followerId, followedId, createdAt }
  class Conversation {
    id
    participants
    isGroup, name
    lastReadAt : Map
    lastMessage : LastMessage
  }
  class Message {
    id, from
    text | spotId | postId
    createdAt
  }
  class AppNotification {
    id
    type : like|comment|follow|rating|mention|edit_*|report_resolved
    actorId, postId, spotId
    text, value
    read
  }
  class EditSuggestion {
    id, spotId, authorId
    changes : Map~FieldChange~
    reason
    status : pending|approved|rejected
    reviewedBy, rejectReason
  }
  class Report {
    id
    targetType : post|comment|spot|user
    targetId, postId
    reporterId
    reason, details
    status : open|resolved|dismissed
    resolution
  }
  class AuditEntry {
    id, actorId
    action
    targetType, targetId
    details
  }

  Spot "1" --> "*" Post : spotId
  Post "1" *-- "1..10" Media
  Post "1" --> "*" Comment
  Post "1" --> "*" Like
  Spot "1" --> "*" Rating
  AppUser "1" --> "*" Favorite
  Favorite "*" --> "1" Spot
  AppUser "1" --> "*" Follow : follower
  AppUser "1" --> "*" Post : authorId
  AppUser "1" --> "*" Spot : authorId
  Conversation "1" --> "*" Message
  Conversation "*" --> "2..20" AppUser : participants
  Message ..> Spot : partage
  Message ..> Post : partage
  AppUser "1" --> "*" AppNotification
  EditSuggestion "*" --> "1" Spot
  Report ..> Post
  Report ..> Spot
  Report ..> AppUser
  AuditEntry ..> AppUser : actorId
```

`Rating` n'a pas de classe Dart : le document `spots/{id}/ratings/{uid}` est écrit par l'API, l'app ne lit que `RatingResult` et les agrégats du spot.

### 4.2 Chemins Firestore

| Chemin | ID | Écrit par |
|---|---|---|
| `spots/{spotId}` | UUID généré par l'app (idempotence hors ligne) | API |
| `spots/{spotId}/ratings/{uid}` | uid du votant | API (transaction) |
| `posts/{postId}` | UUID généré par l'app | API |
| `posts/{postId}/likes/{uid}` | uid | API |
| `posts/{postId}/comments/{commentId}` | automatique | API |
| `users/{uid}` | uid Firebase | propriétaire (champs éditables) ; API (`role`, `status`, `handle`, compteurs) |
| `users/{uid}/favorites/{spotId}` | id du spot | propriétaire |
| `users/{uid}/notifications/{id}` | déterministe pour like/follow | API ; le propriétaire ne modifie que `read` |
| `users/{uid}/devices/{token}` | jeton FCM | API seulement (illisible par le client) |
| `handles/{handle}` | pseudo en minuscules | API (unicité) |
| `follows/{followerId}_{followedId}` | concaténation | API |
| `conversations/{id}` + `/messages/{id}` | `dm_<uidMin>_<uidMax>` pour un 1-à-1 | API |
| `editSuggestions/{id}` | automatique | API |
| `reports/{type}_{cible}_{auteur}` | déterministe (un signalement par personne) | API |
| `auditLog/{id}` | automatique | API (jamais modifié) |
| `settings/moderation` | fixe | API (admin) |

Les posts sont dans une collection racine avec `spotId` plutôt qu'en sous-collection : le fil, le profil et la recherche sont de simples requêtes, et une fusion de spots ne change qu'un champ (justification complète : `docs/README.md` §2.5).
JSON et Firestore sont en camelCase ; côté serveur, Pydantic les mappe en snake_case (`alias_generator=to_camel`).

---

## 5. Répartition des tâches

> À compléter par l'équipe : remplacer `Membre 1`, `Membre 2`, `Membre 3` par les noms et ajuster les lignes à ce que chacun a réellement fait (l'historique Git doit refléter ce tableau).

| Membre | Axes | Tâches réalisées |
|---|---|---|
| Membre 1 | 2.1 Authentification et profil | Connexion e-mail et Google, inscription + pseudo, redirections, profil (avatar, bio, onglets Posts / Spots créés / Signets), abonnements, paramètres (thème, palette, langue persistés) |
| Membre 1 | 2.6 Hors ligne | Base drift, file d'envoi, `SyncService`, connectivité, simulation hors ligne, tâche de fond `workmanager` |
| Membre 2 | 2.2 Fil immersif et carte | Fil d'accueil, carte de post, Immersif plein écran, lecture vidéo, carte `flutter_map` + clustering, rayon, « Autour de moi » |
| Membre 2 | 2.3 Fiche Spot | Page Spot, note et répartition, galerie + lightbox, mini-carte, proposition de modification |
| Membre 3 | 2.4 Création | Assistant 4 étapes, caméra/galerie, annotation par dessin, GPS + géocodage, anti-doublon, validation en temps réel |
| Membre 3 | 2.5 Social et partage | J'aime, commentaires, favoris, partage natif + deep links, messagerie, notifications, push FCM, widget Android |
| Membre 1, 2, 3 | Back-office | Tableau de bord, propositions, signalements, spots, posts, utilisateurs, audit, réglages |
| Membre 1, 2, 3 | Backend | API FastAPI (entités, repositories, routes), règles Firestore, données de démo, tests pytest, déploiement |

---

## 6. Installation et build

### 6.1 Prérequis

| Outil | Version | Usage |
|---|---|---|
| Flutter | 3.50.2 (Dart 3.14) | app ; Material s'importe par `package:material_ui/material_ui.dart` |
| JDK | 17 | build Android, émulateurs Firebase |
| Android SDK | plateforme `compileSdk` de Flutter 3.50 | build et installation de l'APK |
| Xcode + CocoaPods | récents, sur macOS | build iOS |
| Python | 3.11 ou plus | API FastAPI, scripts |
| firebase-tools | 13 | émulateurs Auth + Firestore en local |

Sous Windows, activer le **mode développeur** (liens symboliques exigés par les plugins Flutter).

### 6.2 Récupérer les dépendances

```sh
cd flutteria
flutter pub get
python tool/l10n.py            # fusionne lib/l10n/src/*.arb et lance flutter gen-l10n
# seulement si lib/core/offline/app_database.dart change (fichier .g.dart déjà versionné) :
dart run build_runner build --delete-conflicting-outputs
```

### 6.3 Lancer l'app

**Contre la production** (API `https://hainu.fr/spotshare/api`, projet Firebase `spotshare-dc95e`) : aucune option.

```sh
flutter run                     # téléphone branché ou émulateur
```

**En local, sans toucher la vraie base** (émulateurs Firebase + données de démo + API locale) :

```sh
# depuis la racine du dépôt
tool/dev.sh                     # émulateurs Auth 9099 / Firestore 8080, seed, API sur 127.0.0.1:8000
tool/dev.sh status | seed | stop

# depuis flutteria/
flutter run -d chrome --dart-define=USE_EMULATORS=true --dart-define=API_URL=http://127.0.0.1:8000
# émulateur Android : l'hôte de la machine est 10.0.2.2
flutter run --dart-define=USE_EMULATORS=true --dart-define=EMULATOR_HOST=10.0.2.2 --dart-define=API_URL=http://10.0.2.2:8000
```

Comptes de démo : `<uid>@spotshare.test` (par exemple `me@spotshare.test`, rôle admin), mot de passe défini dans `server/scripts/seed_data.py`. Ils n'existent que dans l'émulateur.

### 6.4 Builds

```sh
flutter build apk --release                 # Android : build/app/outputs/flutter-apk/app-release.apk
flutter build web --no-wasm-dry-run         # web : build/web (ajouter --base-href /spotshare/webapp/ pour hainu.fr)
flutter build ios --release                 # sur macOS
```

iOS, sur un Mac : `cd ios && pod install`, ouvrir `Runner.xcworkspace`, choisir l'équipe de signature, activer la capability *Push Notifications* et déposer la clé APNs (.p8) dans la console Firebase (Cloud Messaging). Le widget iOS (WidgetKit) n'est pas construit ici : étapes dans [`docs/PUSH_WIDGETS.md`](docs/PUSH_WIDGETS.md) §5.
Google Sign-In sur Android : ajouter l'empreinte SHA-1 du keystore de signature dans la console Firebase.

### 6.5 Tests

```sh
cd flutteria && flutter test               # tests unitaires et de widgets
flutter analyze
tool/dev.sh test                            # depuis la racine : tests pytest de l'API contre les émulateurs
```

### 6.6 API (serveur)

```sh
cd server
python -m venv .venv && source .venv/bin/activate   # Windows : .venv/Scripts/activate
pip install -r requirements.txt
cp .env.example .env                                # puis remplir (section 7)
uvicorn main:app --reload                           # http://localhost:8000/docs
```

Déploiement Debian (systemd, nginx, `--root-path /spotshare/api`) : [`../server/README.md`](../server/README.md). Mise à jour après un push : `ssh root@hainu.fr 'sh /opt/spotshare/deploy/update.sh'`.

---

## 7. Variables d'environnement et secrets

### 7.1 App Flutter (`--dart-define`, lues dans `lib/core/config/app_config.dart`)

| Variable | Défaut | Rôle |
|---|---|---|
| `API_URL` | `https://hainu.fr/spotshare/api` | URL de base de l'API, sans `/` final |
| `USE_EMULATORS` | `false` | `true` : Firebase Auth et Firestore pointent vers les émulateurs locaux |
| `EMULATOR_HOST` | `127.0.0.1` | hôte des émulateurs ; `10.0.2.2` sur l'émulateur Android |

Aucune de ces valeurs n'est secrète. Il n'y a **aucune clé d'API secrète dans l'app** :
- les **tuiles de carte** viennent d'OpenStreetMap, qui n'exige pas de clé ;
- le **géocodage** (recherche d'adresse, adresse d'un point GPS) passe par l'API, qui ajoute la clé Geoapify côté serveur ;
- la **configuration Firebase** (`lib/core/firebase/firebase_options.dart` : apiKey, appId, projectId) est publique par conception : elle identifie le projet mais n'ouvre aucun droit. La sécurité repose sur Firebase Auth et les **règles Firestore** (`../firestore.rules`).

### 7.2 Serveur (`server/.env`, jamais commité ; modèle : `server/.env.example`)

| Variable | Exemple | Rôle |
|---|---|---|
| `PUBLIC_URL` | `https://hainu.fr/spotshare/api` | URL publique, pour construire les URLs des médias |
| `GOOGLE_APPLICATION_CREDENTIALS` | `./service-account.json` | compte de service Firebase (Admin SDK : Firestore, Auth, FCM) |
| `GEOAPIFY_API_KEY` | *(secret)* | clé Geoapify (gratuite, sans carte bancaire), ne quitte jamais le serveur |
| `UPLOAD_DIR` | `./uploads` | dossier des photos et vidéos |
| `FIRESTORE_EMULATOR_HOST`, `FIREBASE_AUTH_EMULATOR_HOST`, `GCLOUD_PROJECT` | `127.0.0.1:8080`… | développement seulement, définies par `tool/dev.sh` ; désactivent aussi l'envoi FCM |

`.env`, `service-account.json` et `uploads/` sont dans le `.gitignore` et ne sont jamais écrasés par le script de déploiement.

---

## 8. Choix techniques et paquets

### 8.1 Choix clés

| Choix | Pourquoi |
|---|---|
| **Riverpod 3 sans génération de code** | Obligatoire (Riverpod ou BLoC). Sans `build_runner`, chaque provider se lit et s'explique tel quel ; `.family` + `select` donnent les rebuilds chirurgicaux ; `AsyncValue` couvre Loading/Data/Error ; `overrideWithValue` rend les tests simples. |
| **Lectures Firestore directes, écritures par l'API** | Temps réel et cache hors ligne gratuits côté lecture ; logique critique et compteurs protégés côté écriture (règles Firestore strictes). |
| **API FastAPI auto-hébergée** | Remplace Cloud Functions et Cloud Storage, payants (section 3.3). |
| **UUID générés par l'app** | Un post renvoyé après une coupure n'est pas dupliqué : l'API répond 200 au lieu de 201. Base de la synchronisation hors ligne. |
| **drift pour la file d'envoi** | SQL typé, survit au redémarrage, lisible dans l'isolat de fond de `workmanager`. Le cache de lecture est celui de Firestore (illimité). |
| **OpenStreetMap + `flutter_map`** | Pas de clé, pas de facturation, clustering par plugin. |
| **go_router `StatefulShellRoute`** | 5 onglets à pile indépendante, deep links, redirections d'authentification et du back-office. |
| **Une seule app pour tout** | Mise en page adaptative (`< 900 px` mobile, `≥ 900 px` barre latérale, `≥ 1200 px` colonne de droite) ; le back-office est un ensemble de routes `/admin` protégées par rôle. |

### 8.2 Paquets retenus

| Paquet | Pourquoi |
|---|---|
| `flutter_riverpod` | gestion d'état réactive, injection des repositories |
| `go_router` | navigation déclarative, onglets, deep links, redirections |
| `firebase_core`, `firebase_auth` | sessions persistées, e-mail + mot de passe, OAuth |
| `google_sign_in` | fournisseur OAuth Google sur Android et iOS (popup sur le web) |
| `cloud_firestore` | lectures temps réel, cache hors ligne |
| `firebase_messaging` | push FCM (gratuit sur Spark), jeton, handler d'arrière-plan |
| `flutter_local_notifications` | bannière quand l'app est ouverte, canaux Android, « post publié » (v22 : la v23 exige le SDK Android 37) |
| `home_widget` | pont Dart ↔ widget Android natif |
| `workmanager` | synchronisation en tâche de fond, app fermée comprise |
| `http` | appels à l'API, simple et testable |
| `drift`, `drift_flutter`, `path_provider` | base locale de la file d'envoi, fichiers médias hors ligne |
| `connectivity_plus` | détection du retour du réseau |
| `shared_preferences` | thème, palette, langue persistés |
| `cached_network_image` | cache disque et redimensionnement des images (exigé par le sujet) |
| `video_player` | vidéos courtes du fil et de l'Immersif |
| `image_picker` | caméra et galerie |
| `flutter_map`, `latlong2`, `flutter_map_marker_cluster` | carte OSM, coordonnées, clustering |
| `geolocator` | position GPS, permission |
| `share_plus` | share sheet natif |
| `app_links` | ouverture des liens `https://hainu.fr/spotshare/...` dans l'app |
| `url_launcher` | itinéraire dans l'app de cartes du téléphone |
| `intl`, `flutter_localizations` | FR/EN, formats de nombres et de dates |
| `uuid` | identifiants générés par l'app |
| `collection` | utilitaires de listes (`firstWhereOrNull`, `sortedBy`) |
| `material_ui` | Material 3 (paquet séparé depuis Flutter 3.50) |
| *dev* `mocktail`, `fake_cloud_firestore` | doublures des repositories et Firestore en mémoire pour les tests |
| *dev* `build_runner`, `drift_dev` | génération du code drift |
| *dev* `flutter_lints` | analyse statique |

Côté serveur : FastAPI, Pydantic, `firebase-admin` (Firestore, Auth, FCM), `httpx` (Geoapify), pytest.

---

## 9. Conformité au barème

| Critère du barème | Où c'est fait |
|---|---|
| **Architecture en couches** | `lib/domain/` (13 fichiers d'entités, 16 interfaces de repositories, use cases), `lib/data/` (DTO, `Collections`, 16 `*_impl.dart`, `providers.dart`), `lib/features/*/presentation/` |
| **Riverpod, responsabilités fines** | un provider par repository (`lib/data/providers.dart`) ; providers de zone dans `features/*/presentation/providers/` ; `Notifier`/`AsyncNotifier` pour l'état (`create_notifier.dart`, `preferences.dart`, `admin_filters.dart`…) |
| **Rebuilds isolés** | providers `.family` par id + `ref.watch(x.select(...))` (153 usages de `select`). Prouvé par des tests qui comptent les reconstructions : `test/features/post/post_card_test.dart` (J'aime : seuls le bouton et le compteur se reconstruisent), `test/features/spot/spot_screen_test.dart` (note : seule la carte « Votre note »), `test/features/profile/follow_button_test.dart` (S'abonner), `test/features/feed/feed_providers_test.dart` |
| **États asynchrones explicites** | `AsyncValue` (`core/widgets/async_value_view.dart` : chargement, données, erreur avec réessai) ; classes scellées `Failure` (`core/errors/failure.dart`), `PublishStatus` (`create_state.dart`), `PublishOutcome`, `NotificationTarget`, `SeenStatus` |
| **`build()` ≤ 80 lignes** | 580 méthodes `build()` ; découpage en `StatelessWidget`/`ConsumerWidget` (ex. `features/post/presentation/widgets/`, `features/admin/presentation/widgets/`). Une exception à découper : `_ThresholdCard.build` de `features/admin/presentation/screens/admin_settings_screen.dart` (85 lignes) |
| **`const`** | constructeurs `const` sur tous les widgets statiques (≈ 2 600 occurrences de `const` dans `lib/`) |
| **`setState`** | aucun `setState` de page : seulement de l'état local d'animation ou de survol dans des feuilles de l'arbre (`video_auto_player.dart`, `activity_chart.dart`, `category_donut.dart`, `admin_feedback.dart`) |
| **Responsive mobile/tablette** | `core/layout/breakpoints.dart`, `app_shell.dart` (barre du bas ou barre latérale), `adaptive_sheet.dart` (bottom sheet ou dialogue) ; `LayoutBuilder`/`MediaQuery` dans 16 fichiers ; `SafeArea` dans 23 fichiers |
| **Material 3 clair/sombre** | `core/theme/app_theme.dart`, `palettes.dart` (5 palettes), `spot_colors.dart` (`ThemeExtension`), mode Système/Clair/Sombre persisté (`preferences.dart`) |
| **FR/EN persistés** | `lib/l10n/src/*_fr.arb` / `*_en.arb`, `tool/l10n.py`, `preferencesProvider.setLanguage` (`shared_preferences`) ; langue du téléphone par défaut |
| **Hero** | tags `post-media-<id>` et `spot-cover-<id>` : `core/widgets/post_grid_tile.dart`, `media_carousel.dart`, `features/spot/presentation/widgets/spot_header.dart`, `features/map/presentation/widgets/map_preview.dart`, `map_results.dart`, `features/profile/presentation/widgets/profile_tabs.dart`, `features/messages/presentation/widgets/chat_view.dart` |
| **AnimatedSwitcher et micro-interactions** | 30 fichiers, dont `post/widgets/post_action_buttons.dart` (J'aime, signet), `follow_button.dart`, `create/screens/create_post_screen.dart` (étapes), `immersive/screens/immersive_screen.dart`, `map/widgets/map_preview.dart`, `messages/widgets/message_bubble.dart`, `core/widgets/primary_button.dart` ; cœur animé du double-tap |
| **CachedNetworkImage** | `core/widgets/network_media.dart` (cache disque, images visibles hors ligne ; `<img>` sur le web) |
| **Firebase Auth et sessions** | `data/repositories/auth_repository_impl.dart` (e-mail, Google `signInWithPopup` / `google_sign_in`), `authStateProvider`, redirections dans `core/router/app_router.dart` ; jeton vérifié par `server/auth.py` |
| **Firestore et règles strictes** | `../firestore.rules` (rôles lus dans `users/{uid}.role`, écritures client limitées au profil, aux favoris et à `read` des notifications, tout le reste refusé) ; cache hors ligne dans `core/firebase/firebase_init.dart` |
| **Cloud Functions (équivalent)** | API FastAPI `../server/` : 41 routes, transactions et batchs dans `repositories/`, clé Geoapify dans `routes/geocode.py`, push dans `push.py` (section 3.3) |
| **Carte, géolocalisation, clustering** | `features/map/presentation/widgets/map_view.dart` (`MarkerClusterLayerWidget`), `core/location/location_providers.dart`, `domain/usecases/geo.dart` (Haversine, rayon) |
| **Création complète** | `features/create/` : caméra/galerie (`data/media_device.dart`), annotation, GPS + géocodage (`widgets/location_block.dart`), validation (`providers/create_validation.dart`) |
| **Hors ligne** | `core/offline/` (drift, `sync_service.dart`), `features/create/data/create_post_sync.dart`, `core/background/background_sync.dart` |
| **Social** | J'aime, commentaires, favoris, partage : `features/post/`, `features/spot/`, `core/utils/share_links.dart`, deep links dans `android/app/src/main/AndroidManifest.xml` et `core/router/` |
| **Tests unitaires** | `flutter test` : **309 tests, tous verts**, dans 49 fichiers de `test/` : repositories (`test/data/`, 10 fichiers avec `fake_cloud_firestore`), use cases (`test/domain/`), providers (`*_providers_test.dart`, `create_notifier_test.dart`), API client, file hors ligne, push, widget, préférences, routeur |
| **Tests de widgets critiques** | carte `test/features/map/map_screen_test.dart`, fiche Spot `test/features/spot/spot_screen_test.dart`, formulaires `test/features/create/create_form_widget_test.dart` et `test/core/auth_form_test.dart`, carte de post, commentaires, messages, notifications, paramètres, back-office |
| **Tests serveur** | `../server/tests/` : 13 fichiers pytest (48 fonctions de test) contre les émulateurs (posts, notes, commentaires, médias, fusion, rôles, signalements, push…) |
| **Git** | Conventional Commits avec gitmoji, une branche par zone fusionnée dans `feat/flutteria` |
