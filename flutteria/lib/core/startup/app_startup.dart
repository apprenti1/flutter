import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/create/data/create_post_sync.dart';
import '../offline/offline_providers.dart';

/// Ce qui doit tourner dès l'ouverture de l'app, sans attendre un écran précis.
///
/// - [syncServiceProvider] : vide la file d'envoi au démarrage et au retour du
///   réseau (OFF-07) ;
/// - [createPostSyncProvider] : enregistre le handler `create_post` (zone
///   Création). Sans lui, un post resté en file après un redémarrage ne
///   partirait qu'à la prochaine ouverture de `/create`.
///
/// Lu avec `ref.watch(appStartupProvider)` par la racine de l'app et par
/// l'`AppShell` (lire un provider deux fois ne le crée qu'une fois).
final appStartupProvider = Provider<void>((ref) {
  ref.watch(syncServiceProvider);
  ref.watch(createPostSyncProvider);
});
