import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../features/create/data/create_post_sync.dart';
import '../config/app_config.dart';
import '../firebase/firebase_options.dart';
import '../notifications/local_notifications.dart';
import '../notifications/system_l10n.dart';
import '../offline/offline_providers.dart';
import '../offline/pending_op.dart';
import '../router/routes.dart';
import '../theme/preferences.dart';

/// Tâches de fond (Android, paquet `workmanager`) : vider la file hors ligne
/// même quand l'app est en arrière-plan ou fermée.
///
/// - tâche périodique toutes les 15 min (minimum imposé par Android), réseau requis ;
/// - tâche unique dès que le réseau revient, programmée quand un envoi reste en file.
/// Android choisit le moment exact (économie de batterie) : ce n'est pas instantané.
class BackgroundSync {
  const BackgroundSync._();

  static const periodicTask = 'spotshare-sync-periodic';
  static const oneOffTask = 'spotshare-sync-when-online';

  /// iOS : BGTaskScheduler demande une configuration Xcode (docs/PUSH_WIDGETS.md) ;
  /// on se limite à Android.
  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// À appeler une fois au démarrage de l'app.
  static Future<void> init() async {
    if (!supported) return;
    await Workmanager().initialize(backgroundSyncDispatcher);
    await Workmanager().registerPeriodicTask(
      periodicTask,
      periodicTask,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  }

  /// Un envoi attend le réseau : Android lancera la tâche dès qu'il revient,
  /// même si l'app a été fermée entre-temps.
  static Future<void> scheduleWhenOnline() async {
    if (!supported) return;
    await Workmanager().registerOneOffTask(
      oneOffTask,
      oneOffTask,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingWorkPolicy.keep,
    );
  }
}

/// Point d'entrée natif des tâches de fond (isolat à part, sans interface).
@pragma('vm:entry-point')
void backgroundSyncDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await runBackgroundSync();
      return true;
    } catch (error) {
      debugPrint('synchro de fond : $error');
      return false; // Android réessaiera plus tard
    }
  });
}

/// Initialise Firebase dans l'isolat de fond (sans toucher aux réglages déjà
/// faits si l'app tourne dans le même processus).
Future<void> initFirebaseInBackground() async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
  if (AppConfig.useEmulators) {
    try {
      await FirebaseAuth.instance.useAuthEmulator(AppConfig.emulatorHost, 9099);
    } catch (_) {} // déjà branché
    try {
      FirebaseFirestore.instance.useFirestoreEmulator(AppConfig.emulatorHost, 8080);
    } catch (_) {}
  }
}

/// Vide la file d'envoi comme le ferait l'app, puis annonce les posts publiés.
///
/// On recrée un `ProviderContainer` : les mêmes providers que l'app (file
/// drift, repositories, handler `create_post` de la zone C), sans interface.
Future<void> runBackgroundSync() async {
  await initFirebaseInBackground();
  final user = await FirebaseAuth.instance.authStateChanges().first;
  if (user == null) return; // déconnecté : l'API refuserait l'envoi

  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  try {
    final queue = container.read(offlineQueueProvider);
    final before = pendingPostIds(await queue.all());
    if (before.isEmpty) return;
    await container.read(createPostSyncProvider).flush();
    final published = publishedPostIds(before, await queue.all());
    if (published.isEmpty) return;

    final l10n = await systemL10nFromPrefs();
    final local = LocalNotifications();
    await local.init(l10n);
    for (final postId in published) {
      await local.show(
        id: postId.hashCode & 0x7fffffff,
        title: l10n.systemPostPublishedTitle,
        body: l10n.systemPostPublishedBody,
        channelId: NotificationChannels.sync,
        channelName: l10n.systemChannelSyncName,
        route: Routes.post(postId),
      );
    }
  } finally {
    // Le SyncService relance un envoi 2 s après sa création : on le laisse finir.
    await Future<void>.delayed(const Duration(seconds: 3));
    container.dispose();
  }
}

/// Ids des posts en attente d'envoi (l'id de l'opération = l'UUID du post).
Set<String> pendingPostIds(List<PendingOp> ops) => {
  for (final op in ops)
    if (op.type == createPostOpType && !op.isFailed) op.id,
};

/// Posts sortis de la file pendant l'envoi = publiés (une erreur les aurait
/// laissés en file, en `pending` ou `failed`).
Set<String> publishedPostIds(Set<String> before, List<PendingOp> after) {
  final remaining = {for (final op in after) op.id};
  return before.difference(remaining);
}
