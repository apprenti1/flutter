# Demandes de la zone H (système : push, widget, tâches de fond)

## Pour l'intégration (zone I / orchestrateur)

1. **Paramètres → section « Notifications »** (zone D, `features/settings/`) :
   - `SwitchListTile` lié à `pushEnabledProvider` (`core/notifications/push_providers.dart`) :
     `value: ref.watch(pushEnabledProvider)`, `onChanged: ref.read(pushEnabledProvider.notifier).set`.
     Titre `l10n.systemPushToggle`, sous-titre `l10n.systemPushToggleSubtitle`.
   - Masquer la section si `!ref.watch(pushSupportedProvider)` (web, bureau) ou afficher `l10n.systemPushUnsupported`.
   - Si `ref.watch(pushBlockedProvider).value == true` : sous-titre `l10n.systemPushBlocked` (permission refusée dans les réglages du téléphone).
2. **Déconnexion** : dans les Paramètres, appeler `ref.read(pushAwareSignOutProvider)()` au lieu de `ref.read(signOutProvider)()` (retire le jeton FCM côté API avant de se déconnecter et vide le widget). Sans ce changement, ça reste correct (jeton local supprimé, nettoyé par le serveur au prochain envoi), mais moins propre.
3. **`tool/l10n.py`** : j'ai ajouté la zone `"system": ("system",)` à `ZONE_PREFIXES` (fragments `lib/l10n/src/system_{fr,en}.arb`).
4. **`app.dart`** : je lis `createPostSyncProvider` (zone C) au lieu de `syncServiceProvider` pour que le handler `create_post` soit enregistré dès le lancement. Avant, un post resté en file n'était envoyé qu'après ouverture de l'écran de création.

## Déploiement (production hainu.fr)

1. `git pull` puis `sh /opt/spotshare/deploy/update.sh` : copie `server/push.py`, `entities/device.py`, routes. Pas de nouvelle dépendance Python (`firebase-admin` déjà présent ; ≥ 6.5 suffit).
2. Le compte de service du `.env` (`GOOGLE_APPLICATION_CREDENTIALS`) sert aussi à FCM : rien à ajouter. Vérifier dans la console Google Cloud que l'API « Firebase Cloud Messaging API (V1) » est activée pour `spotshare-dc95e` (elle l'est par défaut sur les projets Firebase récents).
3. Règles Firestore : aucune modification (`users/{uid}/devices` n'est ouvert à aucun client).
4. iOS (plus tard, sur un Mac) : capability Push Notifications + clé APNs dans la console Firebase (voir `docs/PUSH_WIDGETS.md` §6).
