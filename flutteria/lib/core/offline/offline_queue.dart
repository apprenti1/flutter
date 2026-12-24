import 'pending_op.dart';

/// File d'envoi locale. Deux implémentations : drift (mobile, survit au
/// redémarrage, OFF-11) et mémoire (web et tests).
abstract interface class OfflineQueue {
  /// Ajoute ou remplace l'opération de même id.
  Future<void> put(PendingOp op);

  Future<void> remove(String id);

  /// Opérations triées par `createdAt` croissant (ordre d'envoi).
  Future<List<PendingOp>> all();

  /// Même liste, en temps réel (badges « En attente de synchro »).
  Stream<List<PendingOp>> watch();
}
