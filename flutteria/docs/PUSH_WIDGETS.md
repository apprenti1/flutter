# Notifications push, widget d'écran d'accueil et tâches de fond

Ce document explique la zone H (« intégration système ») : ce qui se passe, dans quel fichier, et comment le montrer en soutenance.

## 1. Vue d'ensemble

```
 Léa aime un post ──► API FastAPI ──► Firestore users/{auteur}/notifications/{id}   (pastille ♥ en temps réel)
                         │
                         └─► server/push.py ──► FCM (gratuit, forfait Spark) ──► téléphone de l'auteur
                                                                                   │
            app fermée / en arrière-plan : Android affiche la notification ◄──────┤
            app ouverte : onMessage → notification locale (sauf conversation ouverte)
            toucher : go_router ouvre data.route (/post/p1, /messages/c1…)
            dans tous les cas : le widget d'écran d'accueil est mis à jour
```

Pourquoi c'est gratuit : Firebase Cloud Messaging ne coûte rien, même sur le forfait Spark. Ce qui est payant (Blaze), ce sont les Cloud Functions qu'on utilise d'habitude pour envoyer les push. Ici, c'est notre API (qui tourne déjà sur le serveur Debian) qui envoie les push avec l'Admin SDK `firebase_admin.messaging`, avec le compte de service déjà utilisé pour Firestore.

## 2. Côté serveur (`server/`)

| Fichier | Rôle |
|---|---|
| `push.py` | Construit et envoie les push ; textes FR/EN ; supprime les jetons morts |
| `routes/me.py` | `PUT /me/devices/{token}` (enregistrer ce téléphone), `DELETE /me/devices/{token}` |
| `entities/device.py` | Corps `{platform}` et validation du jeton |
| `repositories/notification_repository.py` | `notify()` écrit la notification **puis** appelle `push.push_notification()` |
| `routes/conversations.py` | `send_message` appelle `push.push_message()` pour les autres participants |
| `tests/test_push.py` | Textes, routes, route des appareils, envoi FCM simulé, jeton mort effacé, panne FCM sans erreur 500 |

Points à savoir expliquer :
- Les jetons sont rangés dans `users/{uid}/devices/{token}` = `{platform, updatedAt}`. Le client ne peut ni les lire ni les écrire (aucune règle Firestore ne l'autorise : refus par défaut).
- Le message FCM est « notification + data ». La partie `notification` est affichée par le système quand l'app ne tourne pas. La partie `data` (`type`, `route`, `conversationId`…) sert à l'app pour savoir quoi ouvrir.
- Android : `priority: high` (livré tout de suite, même en veille), canal `social` ou `messages`, `tag` = id de la conversation (le nouveau message remplace le précédent au lieu de s'empiler).
- La langue du push est celle du destinataire (`users/{uid}.language`), pas celle de l'expéditeur.
- L'envoi se fait dans un `ThreadPoolExecutor` : la requête de l'API répond sans attendre FCM. Une erreur FCM n'est que journalisée (`log.exception`), jamais renvoyée au client.
- Jeton refusé par FCM (`UnregisteredError` : appli désinstallée, jeton supprimé à la déconnexion) → document effacé.
- Avec les émulateurs (`FIRESTORE_EMULATOR_HOST`), `push.ENABLED = False` : rien n'est envoyé, on écrit seulement un log.

Lancer les tests (ils remettent les données de démo dans les émulateurs) : `tool/dev.sh test tests/test_push.py`.

## 3. Côté app (`flutteria/lib/core/`)

| Fichier | Rôle |
|---|---|
| `notifications/push_payload.dart` | Fonctions pures : route à ouvrir (liste blanche), conversation ouverte, faut-il une bannière |
| `notifications/push_service.dart` | Permission, jeton → API, écoute `onMessage`, `onMessageOpenedApp`, `getInitialMessage` |
| `notifications/local_notifications.dart` | `flutter_local_notifications` : 3 canaux (Activité, Messages, Publications), affichage, toucher |
| `notifications/background_push.dart` | `firebaseMessagingBackgroundHandler` (`@pragma('vm:entry-point')`), enregistré dans `main()` |
| `notifications/push_providers.dart` | `pushServiceProvider`, `pushEnabledProvider`, `pushBlockedProvider`, `openConversationIdProvider`, `pushAwareSignOutProvider` |
| `home_widget/home_widget_data.dart` | Données du widget (compteurs, dernier texte) et liens `spotshare://widget/...` → routes |
| `home_widget/home_widget_service.dart` | Lecture/écriture via `home_widget`, mise à jour du widget |
| `background/background_sync.dart` | `workmanager` : tâche périodique (15 min) + tâche « dès que le réseau revient » |
| `system_integration.dart` | `systemIntegrationProvider`, lu une fois dans `app.dart`, qui branche tout |

### Les trois états de l'app

| État | Qui affiche ? | Qui gère le toucher ? |
|---|---|---|
| Premier plan | nous : `onMessage` → `LocalNotifications.show` (pas de bannière si on lit déjà cette conversation : `shouldShowInForeground`) | `onDidReceiveNotificationResponse` → `router.go(route)` |
| Arrière-plan | Android/iOS (partie `notification` du message) | `FirebaseMessaging.onMessageOpenedApp` |
| Fermée | Android/iOS | `getInitialMessage()` au lancement |

La route vient du serveur mais l'app ne lui fait pas confiance aveuglément : `routeFromPushData` n'accepte que `/post/<id>`, `/spot/<id>`, `/user/<id>`, `/messages/<id>`, `/notifications`, `/create`, `/admin...` ; sinon on ouvre les Notifications.

### Jeton FCM et compte

- Connexion → `PushService.register()` : demande la permission (Android 13+ `POST_NOTIFICATIONS`, iOS), lit le jeton, `PUT /me/devices/{token}`. `onTokenRefresh` renvoie le nouveau jeton si FCM le change.
- Réglage « Notifications push » (`pushEnabledProvider`, mémorisé dans les préférences) : coupé → `DELETE /me/devices/{token}` + suppression du jeton local.
- Déconnexion : `pushAwareSignOutProvider` retire le jeton **avant** de se déconnecter (après, l'API refuserait l'appel). Si on se déconnecte autrement, l'app supprime quand même le jeton local et le serveur l'effacera au prochain envoi refusé. Ainsi, un autre compte connecté ensuite sur ce téléphone ne reçoit jamais les push du précédent.

### Push reçu app fermée (isolat de fond)

`firebaseMessagingBackgroundHandler` tourne dans un isolat Dart séparé, sans providers ni interface. La notification est déjà affichée par le système ; le handler met seulement à jour le widget (`HomeWidgetService().recordPush`). Les compteurs y sont approximatifs (+1 par notification, +1 par conversation nouvelle) ; dès que l'app s'ouvre, les providers des pastilles (`unreadNotificationsCountProvider`, `unreadConversationsCountProvider`) les remplacent par les valeurs exactes.

## 4. Tâches de fond (`workmanager`, Android)

- `BackgroundSync.init()` programme `spotshare-sync-periodic` toutes les 15 minutes (le minimum d'Android), avec le réseau comme condition.
- Quand un envoi reste en file **et** que l'on est hors ligne, `scheduleWhenOnline()` programme une tâche unique `spotshare-sync-when-online` (condition : réseau). Android la lance au retour du réseau, même si l'app a été fermée (et après un redémarrage du téléphone : `RECEIVE_BOOT_COMPLETED`).
- `runBackgroundSync()` : initialise Firebase dans l'isolat de fond, attend l'utilisateur connecté (Firebase Auth le relit sur le disque), recrée un `ProviderContainer` avec les mêmes providers que l'app (file drift, repositories, handler `create_post` de la zone C) et appelle `flush()`. Les posts sortis de la file sont publiés : une notification locale « Votre post a été publié » ouvre `/post/<id>`.
- Si l'app et la tâche envoient le même post en même temps, ce n'est pas grave : l'UUID vient de l'app et l'API répond 200 au second envoi (idempotence, OFF-04).
- Limites connues : Android décide du moment exact (Doze, économie de batterie) ; certains constructeurs (Xiaomi, Huawei…) tuent les tâches des apps fermées de force. Le poster de remplacement d'une vidéo est dessiné avec `dart:ui` : il fonctionne dans l'isolat de fond (pas besoin d'écran).
- iOS : `workmanager` y demande BGTaskScheduler (identifiant déjà déclaré dans `Info.plist`), mais iOS ne garantit aucun horaire ; la tâche n'est programmée que sur Android. Sur iOS, la file se vide à la réouverture de l'app (comportement de la fondation).

## 5. Widget Android d'écran d'accueil

| Fichier | Rôle |
|---|---|
| `android/app/src/main/kotlin/fr/hainu/flutteria/SpotShareWidgetProvider.kt` | `HomeWidgetProvider` : lit les valeurs et remplit le layout |
| `res/layout/spotshare_widget.xml` | Logo, bouton « Publier », pastilles Messages / Notifications, dernier texte |
| `res/xml/spotshare_widget_info.xml` | Taille 4×2, redimensionnable, aperçu, description |
| `res/values{,-en,-night,-v31}/` | Textes FR/EN, couleurs claires/sombres de la maquette, arrondi Android 12 |
| `res/drawable/widget_*.xml` | Fond, puces, dégradé du bouton, icônes vectorielles |

Flux : l'app (ou l'isolat de fond) appelle `HomeWidget.saveWidgetData` puis `HomeWidget.updateWidget` → Android appelle `onUpdate` du Kotlin. Chaque zone du widget ouvre l'app avec `spotshare://widget/<action>` (`HomeWidgetLaunchIntent`) ; côté Dart, `HomeWidget.launches(widgetUriToRoute)` donne la route (`/create`, `/messages`, `/notifications`, `/`) et go_router l'ouvre, y compris au lancement à froid.

Ajouter le widget : appui long sur l'écran d'accueil → Widgets → SpotShare.

### iOS (WidgetKit) : non construit ici

Pas de Mac sur ce poste, donc pas d'extension ajoutée (elle casserait le projet Xcode). Étapes sur un Mac :
1. Xcode → File → New → Target → Widget Extension « SpotShareWidget » (SwiftUI).
2. Activer App Groups (`group.fr.hainu.flutteria`) sur Runner et sur l'extension.
3. Dans Dart, appeler `HomeWidget.setAppGroupId('group.fr.hainu.flutteria')` au démarrage et `updateWidget(iOSName: 'SpotShareWidget')`.
4. Dans l'extension, lire `UserDefaults(suiteName: "group.fr.hainu.flutteria")` avec les mêmes clés (`unreadMessages`, `unreadNotifications`, `lastText`) et ouvrir l'app avec `widgetURL(URL(string: "spotshare://widget/create"))`.

## 6. Configuration native

- Android (`AndroidManifest.xml`) : permissions `POST_NOTIFICATIONS`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`, `WAKE_LOCK` ; méta-données FCM (canal par défaut `social`, icône `@drawable/ic_stat_spotshare`, couleur) ; récepteur du widget.
- `android/app/build.gradle.kts` : `isCoreLibraryDesugaringEnabled = true` + `desugar_jdk_libs` (exigé par `flutter_local_notifications`).
- Icône de la barre d'état : vecteur monochrome blanc (`ic_stat_spotshare.xml`). Android n'utilise que sa forme, pas ses couleurs.
- iOS : `Info.plist` → `UIBackgroundModes` (`remote-notification`, `fetch`) et `BGTaskSchedulerPermittedIdentifiers` ; `AppDelegate.swift` → `UNUserNotificationCenter.current().delegate = self`. À faire sur un Mac : capability « Push Notifications » (fichier d'entitlements `aps-environment`) et envoyer la clé APNs (.p8) dans la console Firebase → Paramètres du projet → Cloud Messaging.

## 7. Paquets ajoutés

| Paquet | Pourquoi |
|---|---|
| `firebase_messaging` | Recevoir les push FCM, jeton de l'appareil, handler d'arrière-plan |
| `flutter_local_notifications` | Afficher une notification quand l'app est ouverte (FCM ne le fait pas), canaux Android, notification « post publié ». Version 22 : la 23 exige le SDK Android 37, absent de ce poste |
| `home_widget` | Pont Dart ↔ widget natif (stockage partagé, mise à jour, clics) |
| `workmanager` | Tâches de fond Android (WorkManager de Jetpack), app fermée comprise |

## 8. Démonstration sur le téléphone

1. Installer l'APK, se connecter, accepter les notifications.
2. Sur un autre appareil (ou le web) avec un autre compte : aimer un post, commenter, s'abonner, envoyer un message.
3. App ouverte : bannière (sauf si la conversation est ouverte). App en arrière-plan ou fermée : notification système ; la toucher ouvre le post, le profil ou la conversation.
4. Ajouter le widget SpotShare : les pastilles et le dernier texte changent ; « Publier » ouvre la création.
5. Mode avion, publier un post, fermer l'app, couper le mode avion : quelques instants plus tard, notification « Votre post a été publié ».

Vérifier l'envoi côté serveur : `journalctl -u spotshare-api -f` (une erreur FCM s'y affiche avec `échec de l'envoi push`).
