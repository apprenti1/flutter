import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'drift_offline_queue.dart';
import 'memory_offline_queue.dart';
import 'offline_queue.dart';
import 'pending_op.dart';
import 'sync_service.dart';

/// File d'envoi : SQLite (drift) sur mobile, mémoire sur le web.
final offlineQueueProvider = Provider<OfflineQueue>((ref) {
  if (kIsWeb) return MemoryOfflineQueue();
  final db = AppDatabase();
  ref.onDispose(db.close);
  return DriftOfflineQueue(db);
});

/// Connectivité réelle de l'appareil (wifi, mobile…).
final connectivityProvider = StreamProvider<bool>((ref) async* {
  bool online(List<ConnectivityResult> r) => !r.every((c) => c == ConnectivityResult.none);
  final connectivity = Connectivity();
  try {
    yield online(await connectivity.checkConnectivity());
  } catch (_) {
    yield true; // plateforme sans plugin (tests) : on suppose en ligne
  }
  yield* connectivity.onConnectivityChanged.map(online);
});

/// « Simuler le mode hors ligne » (Paramètres) : coupe le réseau de Firestore
/// et met la file d'envoi en pause. Pratique pour la soutenance.
class OfflineSimulation extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> set(bool simulate) async {
    state = simulate;
    try {
      // Dans le try : sans Firebase initialisé (tests), `instance` lève aussi.
      final firestore = FirebaseFirestore.instance;
      simulate ? await firestore.disableNetwork() : await firestore.enableNetwork();
    } catch (_) {
      // Firestore non initialisé (tests) : seule la file est concernée.
    }
    if (!simulate) unawaited(ref.read(syncServiceProvider).flush());
  }
}

final offlineSimulationProvider = NotifierProvider<OfflineSimulation, bool>(OfflineSimulation.new);

/// En ligne = réseau présent et simulation coupée.
final isOnlineProvider = Provider<bool>((ref) {
  final connected = ref.watch(connectivityProvider).value ?? true;
  return connected && !ref.watch(offlineSimulationProvider);
});

/// Service de synchronisation : vide la file au démarrage et à chaque retour
/// du réseau (OFF-07). Il est lu une fois au démarrage dans `app.dart`.
final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(
    ref.watch(offlineQueueProvider),
    canSync: () => ref.read(isOnlineProvider),
  );
  ref.listen<bool>(isOnlineProvider, (previous, online) {
    if (online && previous != true) unawaited(service.flush());
  });
  // Au démarrage, après l'enregistrement des handlers par les zones.
  // `ref.mounted` : le conteneur a pu être libéré entre-temps (tests).
  Future<void>.delayed(const Duration(seconds: 2), () {
    if (ref.mounted) return service.flush();
  });
  return service;
});

/// Opérations en file (badges « En attente de synchro », bandeau « n en attente »).
final pendingOpsProvider = StreamProvider<List<PendingOp>>(
  (ref) => ref.watch(offlineQueueProvider).watch(),
);

/// Ids des opérations en attente (pour savoir si un post donné est en file).
final pendingOpIdsProvider = Provider<Set<String>>(
  (ref) => {for (final op in ref.watch(pendingOpsProvider).value ?? const <PendingOp>[]) op.id},
);
