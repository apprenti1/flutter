# Demandes de l'agent C (création) à l'orchestrateur

## 1. Enregistrer le handler `create_post` au démarrage (`lib/app.dart`)

Le handler de la file d'envoi est enregistré par `createPostSyncProvider`
(`lib/features/create/data/create_post_sync.dart`). Aujourd'hui seul l'écran de création le lit :
un post resté en file (mobile, drift) après un redémarrage de l'app n'est envoyé qu'à la
prochaine ouverture de `/create`. Ajouter dans `SpotShareApp.build`, à côté de `ref.watch(syncServiceProvider)` :

```dart
import 'features/create/data/create_post_sync.dart';
// ...
ref.watch(createPostSyncProvider); // handler `create_post` (zone C)
```

## 2. Posts en attente dans le fil (zone A)

`pendingCreatedPostsProvider` (`lib/features/create/presentation/providers/create_providers.dart`)
donne les posts créés hors ligne (`Post.pendingSync == true`) construits depuis la file
(`createPostOpType == 'create_post'`). Le fil peut les afficher en tête avec `PendingSyncBadge`.
Leurs médias pas encore envoyés ont une `url` vide (`NetworkMedia` montre l'icône de repli).
Forme du payload : `CreatePostPayload` (`lib/features/create/data/create_post_payload.dart`).

## 3. Test de la fondation (`syncServiceProvider`)

`syncServiceProvider` lance `Future.delayed(2 s, service.flush)`. Dans un test qui crée un
`ProviderContainer` puis le libère en moins de 2 s, ce `flush` lit `isOnlineProvider` sur un
conteneur libéré et lève une erreur dans le test suivant. Les tests de la zone C contournent
en surchargeant `syncServiceProvider`. Piste : vérifier `ref.mounted` avant le `flush` différé.

## 4. Poster des vidéos

Sans ffmpeg sur le serveur, l'API exige un `posterUrl` image. L'app envoie la première image
capturée de l'aperçu (mobile) ou, à défaut (web), une image de remplacement générée
(`drawPosterPlaceholder`). Installer ffmpeg sur hainu.fr donnerait de vrais posters partout.
