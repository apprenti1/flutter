# Contrats de la fondation (à lire par chaque agent de zone)

Ce document décrit ce que la fondation (agent F) fournit et comment s'y brancher.
Règles de code : PLAN §1.2 (Riverpod 3 sans génération de code, `AsyncValue`, `build()` ≤ 80 lignes, `const`, textes via `context.l10n`, commentaires en français).
Material s'importe avec `import 'package:material_ui/material_ui.dart';`.

## 1. Écrans : un fichier de routes par zone

Le routeur (`lib/core/router/app_router.dart`) importe **un fichier par zone** et y lit des widgets précis.
Chaque agent **remplace le contenu** de son fichier, mais garde **les mêmes noms de classes et les mêmes constructeurs**.
Il peut ranger ses écrans dans `screens/`, `widgets/`, `providers/` et les réexporter depuis ce fichier (`export 'screens/feed_screen.dart';`).

| Zone | Fichier | Widgets attendus |
|---|---|---|
| A | `features/feed/presentation/feed_routes.dart` | `FeedScreen()` |
| A | `features/immersive/presentation/immersive_routes.dart` | `ImmersiveScreen()` |
| A | `features/post/presentation/post_routes.dart` | `PostDetailScreen(postId:)` |
| B | `features/spot/presentation/spot_routes.dart` | `SpotScreen(spotId:)` |
| B | `features/map/presentation/map_routes.dart` | `MapScreen()` |
| C | `features/create/presentation/create_routes.dart` | `CreatePostScreen(initialSpotId:)` (nullable) |
| D | `features/search/presentation/search_routes.dart` | `SearchScreen()` |
| D | `features/profile/presentation/profile_routes.dart` | `ProfileScreen(uid:)` |
| D | `features/notifications/presentation/notifications_routes.dart` | `NotificationsScreen()` |
| D | `features/settings/presentation/settings_routes.dart` | `SettingsScreen()` (la version provisoire contient déconnexion + lien Back-office) |
| E | `features/messages/presentation/messages_routes.dart` | `MessagesScreen()`, `ConversationScreen(conversationId:)` |
| G | `features/admin/presentation/admin_routes.dart` | `AdminShell(child:)`, `AdminDashboardScreen`, `AdminSuggestionsScreen`, `AdminReportsScreen`, `AdminSpotsScreen`, `AdminPostsScreen`, `AdminUsersScreen`, `AdminAuditScreen`, `AdminSettingsScreen` |

Besoin d'un paramètre de route en plus ? Écrire la demande dans `flutteria/docs/requests/<agent>.md`.

## 2. Routes et navigation

Chemins (`core/router/routes.dart`, classe `Routes`) :

| Chemin | Écran | Où |
|---|---|---|
| `/login`, `/register` | Auth (fondation) | hors shell |
| `/` · `/search` · `/immersive` · `/map` · `/messages` | racines des 5 onglets (`AppTab`) | `StatefulShellRoute.indexedStack` |
| `/messages/:convId` | `ConversationScreen` | onglet Messages |
| `<préfixe>/post/:postId`, `<préfixe>/spot/:spotId`, `<préfixe>/user/:uid`, `<préfixe>/settings`, `<préfixe>/notifications` | pages empilées | sous **chaque** onglet ; préfixe = `''`, `/search`, `/immersive`, `/map`, `/messages` |
| `/create`, `/create?spotId=s1` | `CreatePostScreen` | plein écran (navigateur racine, sans barre) |
| `/admin`, `/admin/suggestions`, `/admin/reports`, `/admin/spots`, `/admin/posts`, `/admin/users`, `/admin/audit`, `/admin/settings` | back-office | `ShellRoute` séparé, modérateurs et admins (redirection sinon) |

Les liens partagés `https://hainu.fr/spotshare/spot/<id>` et `/spotshare/post/<id>` ouvrent `/spot/<id>` et `/post/<id>` (app_links). Les alias `/home` et `/profile` redirigent vers `/` et `/user/<moi>`.
Déconnecté → `/login?from=<page>` ; après connexion, retour sur `from`.

**Toujours naviguer avec les raccourcis** (`core/router/navigation.dart`, extension sur `BuildContext`) : ils empilent sur l'onglet courant pour que la barre du bas reste sur le bon onglet.

```dart
context.openPost(postId);        // ex. /search/post/p1 si on est sur Rechercher
context.openSpot(spotId);
context.replaceSpot(mergedInto); // redirection d'un spot fusionné (SPOT-27)
context.openUser(uid);           // profil (le sien : uid courant)
context.openSettings();
context.openNotifications();
context.openCreate(spotId: id);  // « Publier ici »
context.openConversation(convId);// bascule sur l'onglet Messages
context.openAdmin();
context.pop();                   // go_router
```

Hero : tags `post-media-<postId>` (premier média) et `spot-cover-<spotId>` (FEED-06).

## 3. Règles NAV (onglets)

- L'`AppShell` (`core/layout/app_shell.dart`) affiche, sur mobile (< 900 px), la **barre du haut** (logo, +, ♥ pastille, avatar) **seulement sur la racine d'un onglet**, sauf Immersif. Les pages empilées et l'Immersif ont leur propre en-tête (`AppBar` avec retour, ou rien).
- La barre du bas est toujours visible ; elle passe en noir sur l'onglet Immersif.
- Desktop (≥ 900 px) : barre latérale à gauche ; le contenu est à droite (centrer soi-même son contenu, `Breakpoints.contentMaxWidth = 630`). Colonne de droite de l'accueil à partir de `Breakpoints.wide` (1200) : `context.isWide`.
- Changer d'onglet ouvre le nouvel onglet à sa racine. Événements (`core/router/tab_events.dart`) :

```dart
ref.listen(tabEventProvider, (_, event) {
  if (event == null || event.tab != AppTab.home) return;
  if (event.kind == TabEventKind.reselected) _scroll.animateTo(0, duration: ..., curve: ...);
  if (event.kind == TabEventKind.left) { /* fermer un état local, etc. */ }
});
```

`currentTabProvider` donne l'onglet actif. Les vidéos (`VideoAutoPlayer`) se mettent en pause toutes seules au changement d'onglet.

## 4. Feuilles et dialogues

```dart
import 'package:flutteria/core/layout/adaptive_sheet.dart';
await showAdaptiveSheet<void>(context, title: l10n.commonShare, builder: (context) => const ShareSheet());
```
Bottom sheet sur mobile, dialogue centré (520 px) sur desktop. Le contenu est construit sans `Scaffold` ; pour une liste longue, renvoyer un `ListView(shrinkWrap: true, ...)`.
Confirmation : `await showConfirmDialog(context, title: ..., body: ..., confirmLabel: ..., destructive: true)` → `bool`.
Toasts : `showInfoSnackBar(context, 'texte')`, `showErrorSnackBar(context, error)` (`core/widgets/error_view.dart`).

## 5. Données : providers (`lib/data/providers.dart`)

Un provider par interface de repository (point d'injection unique, à remplacer dans les tests avec `overrideWithValue`) :
`authRepositoryProvider`, `spotRepositoryProvider`, `postRepositoryProvider`, `userRepositoryProvider`, `mediaRepositoryProvider`, `geocodeRepositoryProvider`, `commentRepositoryProvider`, `likeRepositoryProvider`, `reportRepositoryProvider`, `favoriteRepositoryProvider`, `ratingRepositoryProvider`, `suggestionRepositoryProvider`, `followRepositoryProvider`, `notificationRepositoryProvider`, `conversationRepositoryProvider`, `adminRepositoryProvider`.

Interfaces : `lib/domain/repositories/*.dart`. Implémentations : `lib/data/repositories/*_impl.dart`.
**Implémentées par la fondation** : spots, posts, users, media, geocode, auth ; `NotificationRepository.watchUnreadCount` et `ConversationRepository.watchConversations` (pastilles).
**À implémenter par la zone** (méthodes `UnimplementedError('Zone X : ...')`) :
A → `comment_repository_impl.dart`, `like_repository_impl.dart`, `report_repository_impl.dart` (`report`) ;
B → `favorite_repository_impl.dart`, `rating_repository_impl.dart`, `suggestion_repository_impl.dart` (`submit`) ;
D → `follow_repository_impl.dart`, `notification_repository_impl.dart` (le reste) ;
E → `conversation_repository_impl.dart` (le reste) ;
G → `admin_repository_impl.dart`, `ReportRepository.watchAll`, `SuggestionRepository.watchAll`.
Les DTO existent déjà (`lib/data/dtos/` : `SocialDto.comment/favorite/follow/likeResult/...`, `ConversationDto`, `NotificationDto`, `ModerationDto`). Chemins Firestore : `Collections` (`lib/data/datasources/collections.dart`).

Lectures prêtes à l'emploi :

| Provider | Type | Contenu |
|---|---|---|
| `authStateProvider` | `StreamProvider<String?>` | uid connecté |
| `currentUidProvider` | `Provider<String?>` | uid, lecture synchrone |
| `currentUserProvider` | `StreamProvider<AppUser?>` | profil `users/{uid}` (rôle, statut, compteurs) |
| `signOutProvider` | `Provider<Future<void> Function()>` | déconnexion |
| `allSpotsProvider` | `Provider<AsyncValue<List<Spot>>>` | spots **actifs** |
| `allSpotsIncludingMergedProvider` | `StreamProvider<List<Spot>>` | tous les spots |
| `spotsByIdProvider` | `Provider<Map<String, Spot>>` | index id → spot (nom du spot d'un post) |
| `spotProvider(id)` | `StreamProvider.autoDispose.family<Spot?, String>` | un spot |
| `postsFeedProvider` | `StreamProvider<List<Post>>` | `hidden == false`, `createdAt` décroissant |
| `postProvider(id)` | family | un post (masqué compris : à l'écran de décider) |
| `postsBySpotProvider(spotId)` | family | posts visibles du spot |
| `postsByAuthorProvider(uid)` | family | posts de l'auteur (masqués inclus si c'est moi) |
| `userProvider(uid)` | family | un profil |
| `allUsersProvider` | `StreamProvider<List<AppUser>>` | tous les profils |
| `unreadNotificationsCountProvider` | `StreamProvider<int>` | pastille ♥ |
| `myConversationsProvider` | `StreamProvider<List<Conversation>>` | mes conversations, triées |
| `unreadConversationsCountProvider` | `Provider<int>` | pastille Messages |

Écritures : toujours par le repository (API), sauf profil éditable (`UserRepository.updateProfile`), favoris et `read` des notifications (écriture directe Firestore).
Erreurs : les repositories lèvent des `Failure` (`core/errors/failure.dart`, classe scellée : `NetworkFailure`, `UnauthorizedFailure`, `ForbiddenFailure(code)`, `SuspendedFailure`, `NotFoundFailure`, `ValidationFailure(message)`, `ConflictFailure(message)`, `ServerFailure(statusCode)`, `AuthFailure`, `UnknownFailure`). Message traduit : `failureMessage(context.l10n, error)`.
Pour un changement local (J'aime, signet, note) : provider `.family` par id + `ref.watch(x.select(...))`, et seul le bouton se reconstruit (FEED-04).

Endpoint ajouté avec l'agent S : `POST /me/profile {displayName}` → `{uid, handle}` (idempotent), appelé à l'inscription. `POST /media` → `{url, type, durationSec?, posterUrl?, width?, height?}` (champ multipart `file`, champ texte facultatif `durationSec`).

## 6. Domaine (`lib/domain/`)

- Entités (`domain/entities/entities.dart`) : `Spot`, `SpotDraft`, `Post`, `PostDraft`, `Media`, `Comment`, `Like`, `LikeResult`, `Favorite`, `Follow`, `FollowResult`, `RatingResult`, `AppUser` (`isModerator`, `isSuspended`, `label`), `Conversation` (`isUnreadFor`, `isSeenBy`, `otherParticipant`), `Message`, `MessageDraft.text/.spot/.post`, `AppNotification` + `NotificationType` (8), `EditSuggestion` + `FieldChange`, `Report`, `ReportDraft`, `ReportResult`, `AuditEntry`, `ModerationSettings`, `AdminStats`, `DayActivity`, `TopSpot`, `MergeResult`, `Category` (`wire` = valeur JSON), `GeoPosition` (`GeoPosition.paris`), `Place`. Égalité par valeur, `copyWith`.
- Règles (`domain/usecases/usecases.dart`) : `haversineKm`, `spotsWithinRadius`, `spotsByDistance`, `nearbyDuplicates` (≤ 50 m), `nearbySuggestions` (1 km, 10), `clampRadiusKm` (100 m–10 km), `formatDistance`, `formatCount`, `formatRating`, `formatDuration`, `ratingAverage` (demi-supérieur), `histogramShare`, `extractHashtags`, `extractMentions`, `normalizeForSearch`, `anyWordStartsWith`, `canEditSpot`, `canDeleteSpot`, `canDeleteComment`, `isModerator`, `notificationGroup`, `MediaRules` + `checkCanAddMedia`, `checkVideoDuration`, `checkFileSize`, `checkMediaCount`, `isVideoFilename`, validateurs `SpotValidators`, `TextValidators`, `ProfileValidators`, `AuthValidators` (→ `FieldError`, traduit par `fieldErrorMessage(l10n, error)` de `core/errors/field_error_message.dart`).

## 7. Widgets partagés (`core/widgets/widgets.dart`)

`AppAvatar(url, size, ring)`, `NetworkMedia(url, fit, fallbackIcon)` (web : `<img>` sans CORS ; mobile : cache), `VideoAutoPlayer(media)` (lecture auto muette ≥ 60 % visible, une seule à la fois, son conservé via `videoMutedProvider`, poster, progression, durée), `MediaCarousel(media, currentIndex, onPageChanged, onTap, onDoubleTap, heroTag)` + `CarouselDots(count, index)`, `RatingStars(value, onChanged)`, `CategoryChip(category, selected, onTap)` + `categoryIcon` + `categoryLabel`, `PostGridTile(post, onTap, heroTag)`, `SpotListTile(spot, distanceKm, thumbnails, onTap, trailing)`, `AsyncValueView(value, data, onRetry)`, `EmptyState(icon, message, action)`, `ErrorView(error, onRetry)`, `OfflineBanner` (déjà dans l'AppShell), `PendingSyncBadge(compact)`, `SectionHeader(title, actionLabel, onAction)`, `PrimaryButton(label, onPressed, loading, icon)`, `ConfirmDialog`, `CountBadge(count, child)`, `SpotShareLogo`, `VisibilityListener`.
Couleurs de la maquette : `context.colors` (`bg`, `surface`, `surface2`, `fg`, `muted`, `line`, `like`, `star`, `primary`, `onPrimary`, `ringGradient`). Utilitaires : `timeAgo(l10n, date)`, `distanceText(l10n, km)`, `Debouncer`, `spotShareUrl(id)`, `postShareUrl(id)`.

## 8. Préférences, localisation

- `preferencesProvider` (`core/theme/preferences.dart`) : `themeMode`, `palette` (`AppPalette`, 5 valeurs avec `swatch` et `label`), `languageCode` ; méthodes `setThemeMode`, `setPalette`, `setLanguage(String?)` (`null` = téléphone).
- Position : `currentLocationProvider` (`FutureProvider<UserLocation>` : `position`, `isFallback`) et `currentPositionProvider` (`GeoPosition`, toujours disponible, repli place de la République). Relire le GPS : `ref.invalidate(currentLocationProvider)`.

## 9. Traductions

1. Écrire ses clés dans `lib/l10n/src/<zone>_fr.arb` et `<zone>_en.arb` (zones : `feed`, `spot`, `create`, `people`, `messages`, `admin`). Ne jamais éditer `lib/l10n/app_fr.arb`/`app_en.arb` (générés).
2. Préfixes obligatoires : feed → `feed`, `immersive`, `post`, `comment`, `share` ; spot → `spot`, `map`, `rating`, `suggestion` ; create → `create` ; people → `people`, `search`, `profile`, `notif`, `settings`, `follow` ; messages → `messages`, `conv`, `chat` ; admin → `admin`. Les clés communes (`nav*`, `common*`, `auth*`, `error*`, `time*`, `category*`, `offline*`, `core*`) sont dans `core_*.arb` (fondation) : les réutiliser.
3. Les paramètres se déclarent dans le fichier FR (`"@cle": {"placeholders": {...}}`).
4. Lancer `python tool/l10n.py` depuis `flutteria/` (vérifie doublons, préfixes, FR = EN, puis `flutter gen-l10n`). Verrou : plusieurs exécutions simultanées sont sûres.
5. Dans le code : `context.l10n.feedLikeCount(...)` (`import 'package:flutteria/core/l10n/l10n.dart';`). `context.languageCode` pour formater les nombres.

## 10. Hors ligne (`core/offline/`)

```dart
final sync = ref.read(syncServiceProvider);
// À l'enregistrement (une fois, ex. dans un provider de la zone lu au démarrage de l'écran) :
sync.registerHandler('create_post', (payload, save) async {
  // 1. envoyer les médias locaux et mémoriser les URLs : await save({...payload, 'media': uploaded});
  // 2. POST /spots si nouveau spot (UUID de l'app), 3. POST /posts (UUID de l'app).
});
// Mettre en file (envoi immédiat si en ligne) :
await sync.enqueue(postId, 'create_post', payloadJson);
```

- Le handler doit être **idempotent** (UUID fournis par l'app, 200 = succès).
- `NetworkFailure`, 401 et 5xx → l'opération reste `pending` et sera retentée au retour du réseau ; toute autre `Failure` (422, 403 `suspended`…) → `failed`, plus retentée. `sync.discard(id)` la retire.
- `pendingOpsProvider` (`StreamProvider<List<PendingOp>>`) et `pendingOpIdsProvider` (`Set<String>`) pour afficher `PendingSyncBadge` ; `Post.pendingSync` existe pour les posts construits depuis la file.
- `isOnlineProvider` (réseau et simulation), `offlineSimulationProvider` (`ref.read(offlineSimulationProvider.notifier).set(true)` : Firestore hors réseau + file en pause).
- Mobile : drift (`pending_ops`, survit au redémarrage) ; web : file en mémoire.
- Fichiers locaux : sur mobile, copier les médias dans le dossier de l'app (`path_provider`) et mettre leurs chemins dans le payload ; sur le web, garder les octets en mémoire (pas de persistance).

## 11. Développement local

```sh
# émulateurs (depuis la racine du dépôt) ou tool/dev.sh de l'agent S
export JAVA_HOME=~/dev/jdk-17 PATH=~/dev/jdk-17/bin:$PATH
~/dev/firebase-tools/node_modules/.bin/firebase emulators:start --only auth,firestore --project spotshare-dc95e
# app web sur les émulateurs + API locale
flutter run -d web-server --web-port 8771 --dart-define=USE_EMULATORS=true --dart-define=API_URL=http://127.0.0.1:8000
```

`flutter build web` échoue avec le code 5 si un serveur (ex. `python -m http.server`) sert encore `build/web` : l'arrêter avant de reconstruire.
Sur l'émulateur Android, l'API locale est `--dart-define=API_URL=http://10.0.2.2:8000` (http autorisé en debug).
