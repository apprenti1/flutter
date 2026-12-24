# Flutteria : plan de réalisation complète de SpotShare

`flutteria/` est une implémentation **complète, générée en autonomie par Claude**, de l'app SpotShare décrite par les maquettes (`maquettes/mobile.html`, `desktop.html`, `admin.html`, `BRIEF.md`) et par la spécification métier (`docs/README.md`, modèle v2, décisions §8.2).
Elle est indépendante de `app/`, que l'utilisateur écrit à la main et que personne ne touche. `_archive/` ne sert pas.

Sources de vérité, par ordre de priorité :
1. `docs/README.md` §8.2 (décisions v2 tranchées), puis les règles de §3 (identifiants `POST-03`, `MOD-15`, etc.).
2. `maquettes/BRIEF.md`, puis le rendu des maquettes. Captures de référence : `maquettes/captures/{mobile,desktop,admin}/*.png` et les vidéos `maquettes/captures/visite-*.mp4`.
3. Ce plan.

Une simulation propre aux maquettes n'est pas reproduite : la réponse automatique 2 s plus tard dans Messages, la date figée « maintenant » et le faux GPS. À la place, les vraies données passent par Firestore et l'API.

---

## 1. Architecture

### 1.1 Pile technique (déjà dans `pubspec.yaml` ; aucun agent n'y ajoute de paquet sans passer par l'orchestrateur)

| Besoin | Paquet |
|---|---|
| État | `flutter_riverpod` 3 **sans génération de code** (`Provider`, `StreamProvider`, `FutureProvider`, `Notifier`, `AsyncNotifier`, `.family`) |
| Navigation | `go_router` (`StatefulShellRoute.indexedStack` pour les 5 onglets) |
| Backend | `firebase_core`, `firebase_auth` (e-mail + mot de passe), `cloud_firestore` (lectures, temps réel, cache hors ligne), `http` (écritures via l'API FastAPI) |
| Hors ligne | `drift` + `drift_flutter` (file d'envoi + cache), `connectivity_plus`. Sur le web : file d'envoi en mémoire (pas de wasm) |
| Médias | `cached_network_image`, `video_player`, `image_picker` |
| Carte | `flutter_map` + `latlong2` + `flutter_map_marker_cluster` (tuiles OSM), `geolocator` |
| Divers | `share_plus`, `url_launcher` (itinéraire), `app_links` (deep links), `intl`, `uuid`, `shared_preferences`, `collection` |
| Tests | `flutter_test`, `mocktail`, `fake_cloud_firestore` |

Flutter 3.50 : Material s'importe avec `import 'package:material_ui/material_ui.dart';` (pas `package:flutter/material.dart`).

### 1.2 Couches (Clean Architecture)

```
lib/
  main.dart                  // init Firebase (+ émulateurs), ProviderScope, runApp
  app.dart                   // MaterialApp.router : thème, langue, router
  core/                      // technique, sans métier
    config/app_config.dart   // API_URL, USE_EMULATORS (--dart-define)
    firebase/                // firebase_options.dart, firebase_init.dart
    api/api_client.dart      // HTTP + jeton + mapping des erreurs (API-01 à API-07, API-14)
    errors/                  // failure.dart (sealed), failure_message.dart
    theme/                   // palettes, ThemeData clair/sombre, préférences
    l10n/                    // extension context.l10n
    router/                  // app_router.dart, routes.dart (noms et chemins)
    layout/                  // AppShell mobile/desktop, breakpoints, showAdaptiveSheet
    offline/                 // base drift, file d'envoi, SyncService, connectivité, simulation hors ligne
    location/                // position (geolocator, repli place de la République)
    utils/                   // geo (Haversine), time_ago, format_number, debounce
    widgets/                 // widgets partagés (voir 1.6)
  domain/                    // métier pur (aucun import Firebase/Flutter UI)
    entities/                // Spot, Post, Media, AppUser, Comment, Conversation, Message, AppNotification,
                             // EditSuggestion, Report, AuditEntry, Category, enums
    repositories/            // interfaces abstraites (une par domaine)
    usecases/                // règles testables (anti-doublon 50 m, filtre rayon, validation, couverture…)
  data/
    dtos/                    // fromFirestore / toJson (camelCase)
    datasources/             // Firestore (lecture) et API (écriture) par domaine
    repositories/            // implémentations des interfaces du domaine
    providers.dart           // providers Riverpod des repositories (point d'injection unique)
  features/<feature>/presentation/
    screens/  widgets/  providers/   // un dossier par fonctionnalité
  l10n/
    src/<zone>_fr.arb, src/<zone>_en.arb   // un couple de fichiers par zone (évite les conflits)
    app_fr.arb, app_en.arb                  // GÉNÉRÉS par tool/l10n.py, ne pas éditer
```

Règles de code (notées dans le sujet) :
- Toute valeur asynchrone passe par `AsyncValue` (`.when(data/loading/error)`) ou une classe scellée. Jamais de `setState` global.
- Aucun `build()` de plus de **80 lignes** : découper en `StatelessWidget`s. `const` partout où c'est possible.
- Un changement local (J'aime, signet, note) ne reconstruit que son widget : provider `.family` par id et `ref.watch(x.select(...))`.
- Lectures **directes Firestore** (temps réel) ; écritures **uniquement via l'API**, sauf profil éditable, favoris et `read` des notifications (SEC v2).
- Requête de `posts` côté utilisateur : toujours `where('hidden', isEqualTo: false)` (SEC-15).
- Texte affiché : toujours via `context.l10n` (FR et EN), jamais en dur.
- Code lisible et commenté en français sur les points non évidents : l'étudiant doit pouvoir l'expliquer.

### 1.3 Données

Modèle v2 de `docs/README.md` §2.5–2.7 : collections racines `spots`, `posts` (avec `spotId`), `users`, `follows`, `conversations`, `editSuggestions`, `reports`, `auditLog`, `settings/moderation`, `handles` ; sous-collections `spots/{id}/ratings`, `posts/{id}/likes`, `posts/{id}/comments`, `users/{uid}/favorites`, `users/{uid}/notifications`, `conversations/{id}/messages`.
Décision 23 : le rôle est le champ `users/{uid}.role`, lu par les règles avec `get()` ; pas de custom claim.
Décision 22 : la carte et l'anti-doublon chargent tous les spots et filtrent avec Haversine dans l'app.
Décision 21 : la recherche filtre côté app les données chargées.

### 1.4 Routes (`core/router/routes.dart`)

| Chemin | Écran | Onglet |
|---|---|---|
| `/login`, `/register` | Connexion, inscription | hors shell |
| `/` | Accueil (fil) | 0 |
| `/search` | Recherche | 1 |
| `/immersive` | Immersif | 2 |
| `/map` | Carte | 3 |
| `/messages`, `/messages/:convId` | Liste, conversation | 4 |
| `/notifications` | Notifications | shell (desktop : entrée de barre latérale) |
| `/create` | Créer un post (assistant 4 étapes) | plein écran |
| `/post/:postId` | Détail d'un post | empilé sur l'onglet courant |
| `/spot/:spotId` | Page Spot | empilé |
| `/user/:uid` | Profil (le sien ou celui d'un autre) | empilé |
| `/settings` | Paramètres | empilé |
| `/admin`, `/admin/suggestions`, `/admin/reports`, `/admin/spots`, `/admin/posts`, `/admin/users`, `/admin/audit`, `/admin/settings` | Back-office | shell admin séparé, réservé à `moderator` et `admin` (redirection) |

Deep links (décision 4) : `https://hainu.fr/spotshare/spot/<id>` → `/spot/<id>`, `/spotshare/post/<id>` → `/post/<id>`.
Changer d'onglet remet l'onglet quitté à sa racine et met ses vidéos en pause ; toucher l'onglet actif remonte en haut (NAV).

### 1.5 Mise en page

- **Mobile** (< 900 px de large) : barre du haut (logo SpotShare ; +, ♥ avec pastille, avatar), 5 onglets en bas (Accueil · Rechercher · Immersif · Carte · Messages avec pastille). En Immersif, la barre du bas passe en sombre.
- **Desktop/tablette** (≥ 900 px) : barre latérale (Accueil · Rechercher · Immersif · Carte · Messages · Notifications · Créer · Profil ; en bas Paramètres et Back-office si modérateur ou admin), colonne de droite sur l'accueil (≥ 1200 px).
- Feuilles : `showAdaptiveSheet` = bottom sheet sur mobile, dialogue centré sur desktop (les maquettes font pareil).
- Back-office : barre latérale admin + barre du haut ; pensé pour desktop, utilisable sur tablette.

### 1.6 Widgets partagés (`core/widgets/`, fournis par la fondation)

`AppAvatar`, `NetworkMedia` (image avec repli d'erreur, compatible web), `VideoAutoPlayer` (lecture auto sans le son quand visible, bouton son, barre de progression, durée), `MediaCarousel`, `RatingStars` (affichage + saisie), `CategoryChip` / `categoryIcon`, `PostGridTile` (badge ▶ pour vidéo), `SpotListTile` (bandeau de 3 vignettes), `AsyncValueView`, `EmptyState`, `ErrorView`, `OfflineBanner`, `PendingSyncBadge`, `SectionHeader`, `PrimaryButton`, `ConfirmDialog`.

### 1.7 Thèmes, langue, préférences

- 5 palettes (`maquettes/assets/core.js` `THEMES` et `themes.css`) : sunset (défaut), vinyl, ghost, ocean, grape. Modes Système / Clair / Sombre. Neutres de `themes.css` (`--bg`, `--surface`, `--surface-2`, `--fg`, `--muted`, `--line`, `--like`, `--star`) exposés par une `ThemeExtension<SpotColors>`.
- Langue FR/EN (décision 1 : langue du téléphone si FR ou EN, sinon FR), persistée dans `shared_preferences` ; mode et palette aussi (décision 2).

### 1.8 Hors ligne

- Firestore garde son cache hors ligne (lectures).
- La file d'envoi (`core/offline/`) stocke les opérations d'écriture vers l'API : `{id, type, payload, createdAt, attempts, lastError}`. Chaque zone enregistre un *handler* par `type`, par exemple `create_post` (envoi des médias locaux puis `POST /posts` avec l'UUID généré par l'app, donc idempotent).
- `SyncService` vide la file au retour du réseau. Badge « En attente de synchro » sur les posts en file.
- Réglage « Simuler le mode hors ligne » (Paramètres) : `disableNetwork()` Firestore + file d'envoi en pause, pratique pour la soutenance.

---

## 2. Environnement de développement local (sans toucher la vraie base)

- Émulateurs Firebase : `firebase.json` à la racine (Auth 9099, Firestore 8080). firebase-tools 13 est installé dans `~/dev/firebase-tools` (Java 17 : `JAVA_HOME=~/dev/jdk-17`).
- `tool/dev.sh` (racine du dépôt, fourni par l'agent Serveur) :
  1. démarre les émulateurs ;
  2. lance `server/scripts/seed.py --emulator`, qui reprend les données de `maquettes/assets/data.js` (mêmes ids `s1`…, `p1`…, uids `me`, `lea`…) et crée les comptes de test dans l'émulateur Auth ;
  3. lance l'API locale sur `http://127.0.0.1:8000`, branchée sur les émulateurs (`FIRESTORE_EMULATOR_HOST`, `FIREBASE_AUTH_EMULATOR_HOST`), avec CORS ouvert en dev.
- App : `flutter run -d web-server --web-port <port> --dart-define=USE_EMULATORS=true --dart-define=API_URL=http://127.0.0.1:8000`.
- Comptes de test : définis dans `server/scripts/seed_data.py` (e-mails `@spotshare.test`, compte principal `me` = Elias, rôle admin).
- Captures pour vérification visuelle : Playwright (Python) dans `C:/Users/AITBOU~1/AppData/Local/Temp/claude/s/622510504616/scratchpad/rec/Scripts/python`.

---

## 3. Découpage en lots et agents

L'orchestrateur (session principale) gère `pubspec.yaml`, les fusions, la vérification finale et les commits sur `feat/flutteria`.
Chaque agent ne modifie **que les chemins qu'il possède**. Un besoin hors de son périmètre va dans `flutteria/docs/requests/<agent>.md`, et l'orchestrateur l'intègre.

### Phase 1 (en parallèle)

**F · Fondation** : possède `flutteria/lib/{main.dart,app.dart,core/**,domain/**,data/**}`, `flutteria/lib/features/auth/**`, `flutteria/tool/**`, `flutteria/l10n.yaml`, `flutteria/lib/l10n/src/core_*.arb`, `flutteria/test/core/**`, `flutteria/test/domain/**`, `flutteria/web/**`, `flutteria/android/**`, `flutteria/ios/**`.
- Tout le §1 : config, Firebase + émulateurs, ApiClient + Failures, thèmes + préférences, l10n + `tool/l10n.py`, router complet avec **écrans provisoires** pour chaque route (un fichier `features/<x>/presentation/<x>_routes.dart` par zone, que l'agent de la zone remplacera), AppShell mobile/desktop, widgets partagés, hors ligne (drift + mémoire web), localisation.
- **Domaine complet** : toutes les entités et **toutes les interfaces de repositories** (spots, posts, comments, users, follows, favorites, ratings, conversations, notifications, suggestions, reports, admin, media, geocode), avec les DTO.
- Implémentations data pour **spots, posts, users, media (upload), geocode**. Les autres repositories sont implémentés par leur zone.
- Authentification : connexion et inscription (e-mail + mot de passe, création du profil et du pseudo via l'API), redirections.
- Android : permissions (caméra, localisation, internet), deep links ; iOS : clés `Info.plist`.
- Tests unitaires : ApiClient, Failures, geo, use cases du domaine.

**S · Serveur** : possède `server/**`, `firestore.rules`, `firestore.indexes.json`, `firebase.json`, `tool/dev.sh`.
- Contrat API v2 complet (`docs/README.md` §3.14 « Contrat API v2 proposé ») en gardant le style actuel (une entité, un repository et un fichier de routes par domaine), plus `PUT /me/profile-init` si nécessaire pour créer le profil et le pseudo à l'inscription.
- Rôles lus dans `users/{uid}.role` (décision 23), statut suspendu (403 `code=suspended`), notifications créées par l'API, journal d'audit, masquage automatique, fusion, statistiques.
- `POST /media` : image ou vidéo MP4, durée mesurée avec `ffprobe` si disponible, sinon valeur envoyée par le client et bornée à 60 s ; poster.
- CORS en dev (origines `http://localhost:*` et `http://127.0.0.1:*`).
- `firestore.rules` v2 (matrice SEC-13 à SEC-34) et `firestore.indexes.json`.
- `server/scripts/seed.py` (émulateur par défaut ; `--prod` exige une confirmation explicite et n'est pas lancé par l'agent) et `tool/dev.sh`.
- Tests `pytest` contre les émulateurs.

### Phase 2 (en parallèle, chaque agent dans son worktree, après la fusion de la phase 1)

| Agent | Possède | Écrans et fonctions (maquettes à lire) |
|---|---|---|
| **A · Fil & posts** | `features/{feed,immersive,post}/**`, `data/**/(comment|like|report)*`, `l10n/src/feed_*.arb`, `test/features/{feed,immersive,post}/**` | Accueil : rangée « Publier » + filtres catégorie, carte de post (auteur, spot cliquable, distance, carrousel photo/vidéo, double-tap J'aime, commenter, partager, signet, 5 étoiles de note rapide, « Voir les n commentaires »). Feuilles : menu du post, signalement, partage (vers une conversation ou externe), commentaires. Immersif plein écran vertical (snap, autoplay, actions à droite, spot + légende en bas). Détail d'un post + lightbox zoom. Desktop : colonne de droite, modale de détail avec suivant/précédent. (`mobile.html` : `renderHome`, `renderFeedList`, `renderImmersive`, `openCommentsSheet`, `openShareSheet`, `openReportSheet`, `openPostMenu`, `openLightbox` ; `desktop.html` : `renderFeed`, `renderDetail`, `renderRightColumn`, `renderImmersive`, `openPost`, `openShare`, `openReport`) |
| **B · Spots & carte** | `features/{spot,map}/**`, `data/**/(rating|favorite|suggestion)*`, `l10n/src/spot_*.arb`, `test/features/{spot,map}/**` | Page Spot (couverture, note moyenne + répartition, votre note, signet, partager, itinéraire, mini-carte, Modifier ou Proposer une modification avec diff, Signaler, grille des posts, « Publier ici »). Carte : clusters avec vignettes, aperçu, repère (appui long / clic droit / bouton), rayon 100 m–10 km avec cercle, liste spots/posts dans le rayon, filtres catégorie, « Autour de moi ». (`renderMapShell`, `renderMapList`, `renderMapPreview`, `renderMapCats` ; desktop `renderSpotPage`, `renderSpotEdit`, `renderMap*`) |
| **C · Création** | `features/create/**`, `l10n/src/create_*.arb`, `test/features/create/**` | Assistant 4 étapes : médias (caméra, galerie, vidéo ≤ 60 s, ordre réglable, 10 max), annotation (dessin sur photo → image exportée), choix du spot (proches triés par distance + recherche ; nouveau spot : nom 3–80, catégorie, GPS ou adresse géocodée, tags, description ; anti-doublon 50 m « Utiliser ce spot »), légende ≤ 2200 avec validation en temps réel, publication ; hors ligne → file d'envoi + badge. (`renderCreate`, `renderSpotSuggestions`, `renderLocationBlock`, `renderDupBlock`, `renderAddressSuggestions`, `renderTagChips`, `renderCategoryPicker` ; desktop `renderCreate`, `renderNsLocation`) |
| **D · Personnes** | `features/{search,profile,notifications,settings}/**`, `data/**/(follow|notification)*`, `l10n/src/people_*.arb`, `test/features/{search,profile,notifications,settings}/**` | Recherche (onglets Spots/Posts/Utilisateurs/Tags, grille Explorer, historique), Profil (stats, bio, onglets Posts/Spots créés/Signets, S'abonner/Message, modifier le profil + avatar + pseudo), Notifications (groupées, clic → cible, tout marquer lu), Paramètres (mode, 5 palettes avec aperçu, langue, compte, déconnexion avec confirmation, simulation hors ligne, lien Back-office). |
| **E · Messages** | `features/messages/**`, `data/**/(conversation|message)*`, `l10n/src/messages_*.arb`, `test/features/messages/**` | Liste (recherche, non lus en gras, heure), conversation (bulles, heure, « Vu », cartes de spot/post partagés cliquables, emoji rapides), nouvelle conversation, groupe nommé, membres, quitter le groupe. Desktop : deux volets. (`renderMessages`, `openMembersSheet` ; desktop `renderMessages`, `renderConvPane`, `renderChatPane`, `renderNewMsg`) |
| **G · Back-office** | `features/admin/**`, `data/**/admin*`, `l10n/src/admin_*.arb`, `test/features/admin/**` | Tout `admin.html` : tableau de bord (indicateurs, graphique 14 jours en CustomPainter, top spots, popovers), propositions (filtre de statut, diff, approuver/refuser avec motif), signalements (groupés, aperçu, masquer, supprimer le commentaire, suspendre, classer sans suite, fusion avec choix de la cible), spots (table triable + recherche, tiroir d'édition avec carte), posts (table + vignettes, masquer/afficher), utilisateurs (rôle réservé à l'admin, suspendre/réactiver), audit (période), réglages de modération, thème. |

### Phase 2 bis (demande de l'utilisateur : « une app complète et parfaitement intégrée »)

**H · Système** : notifications push FCM (gratuites sur Spark, envoyées par l'API à chaque notification et message, ouverture de la bonne page au toucher, premier plan / arrière-plan / app fermée), notifications locales, tâche de fond `workmanager` qui vide la file hors ligne app fermée, widget Android d'écran d'accueil (non lus, dernière notification, bouton Publier). Détails dans `docs/PUSH_WIDGETS.md`.

**I · Intégration** (après G) : traite les demandes croisées de `docs/requests/*.md` (bouton Message du profil, partage dans une conversation, posts en attente dans le fil, `/map?spot=`, `/search?q=#tag`, propositions en attente, réglage des notifications…).

### Phase 3 (orchestrateur + agent QA)

1. Fusion des worktrees, `python tool/l10n.py`, `flutter analyze` (0 problème), `flutter test` (tout vert).
2. Recette visuelle : app web sur les émulateurs, parcours complet des vidéos de maquette (mobile 390×844, desktop 1440×900, admin 1440×900), captures comparées à `maquettes/captures/`, liste des écarts corrigés par les agents concernés.
3. `flutter build apk --debug` (compilation Android) et `flutter build web`.
4. README de `flutteria/` : captures clair/sombre, schéma d'architecture, modèle de données, installation, variables d'environnement, justification des paquets.

### Phase 4 (seulement avec l'accord de l'utilisateur)

Déploiement de l'API v2 sur hainu.fr, publication des règles et index Firestore (`firebase deploy --only firestore`, nécessite `firebase login`), données de démo en production, build web sur `/spotshare/webapp/`.

---

## 3 bis. Barème du PDF (`Consignes détaillées.pdf`, Sujet 1) : où chaque point est couvert

| Barème | Exigence | Où |
|---|---|---|
| Architecture & état (10) | couches Presentation/Domain/Data/Repositories ; Riverpod fin ; rebuild isolé (J'aime, signet, note) ; AsyncValue Loading/Data/Error | `domain/`, `data/`, `features/*/presentation` ; providers `.family` + `select` |
| UI (8) | build() ≤ 80 lignes ; `const` partout (lint `prefer_const_constructors` activé) ; responsive mobile/tablette (`LayoutBuilder`/`MediaQuery`) ; Material 3 clair/sombre ; FR/EN persistés ; **Hero** liste/carte → fiche (vignette de post → détail, couverture de spot → page Spot, marqueur/aperçu carte → page Spot) ; **AnimatedSwitcher** pour les états (J'aime, signet, onglets, étapes) ; micro-interactions (cœur du double-tap) ; SafeArea | toutes les zones |
| Backend (8) | Firebase Auth e-mail + **OAuth Google** ; sessions persistées ; Firestore + règles strictes par rôle ; logique serveur + clé Geoapify cachée (API FastAPI auto-hébergée à la place de Cloud Functions, plan Spark sans carte bancaire : justifié dans le README) | `features/auth`, `server/`, `firestore.rules` |
| Fonctionnel (8) | carte + géolocalisation + **clustering** fluides ; création complète avec photo caméra + annotation + validation ; hors ligne (cache Firestore, images en cache, file d'envoi) ; favoris, commentaires, partage natif + deep links | zones B, C, A |
| Tests (6) | unitaires : repositories, use cases, providers ; **widgets : carte, fiche Spot, formulaires** | `test/` de chaque zone |
| Soutenance (60) | historique Git propre (Conventional Commits) ; démo fluide sur téléphone ; code explicable | commits par zone, README |

## 4. Définition de « terminé » pour chaque agent

- `flutter analyze` sans aucun problème sur ses fichiers ; ses tests passent (`flutter test test/<ses dossiers>`).
- Chaque bouton de ses écrans fait quelque chose de visible (pas de bouton mort, pas de « bientôt disponible ») et les états chargement / vide / erreur / hors ligne existent.
- Textes en FR et EN dans ses fichiers `.arb`.
- `build()` ≤ 80 lignes, `const`, aucun `setState` global.
- Captures de ses écrans (mobile et desktop) prises contre les émulateurs, rangées dans `flutteria/docs/qa/<agent>/`, et comparées à celles de la maquette.
- Commit(s) gitmoji + Conventional Commits, une ligne, en français, sans trailer, limités à ses chemins.
- Un compte rendu : ce qui est fait, ce qui reste, les demandes faites à l'orchestrateur.
