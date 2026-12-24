import 'dart:async';

import '../errors/failure.dart';
import 'offline_queue.dart';
import 'pending_op.dart';

/// Enregistre la nouvelle version du payload (ex. URLs des médias déjà
/// envoyés, pour qu'une reprise ne les renvoie pas : OFF-15).
typedef SavePayload = Future<void> Function(Map<String, dynamic> payload);

/// Envoie une opération à l'API. Doit être idempotent (UUID fourni par l'app).
typedef SyncHandler = Future<void> Function(Map<String, dynamic> payload, SavePayload save);

/// Vide la file d'envoi quand le réseau est là (OFF-07).
///
/// Chaque zone enregistre un handler par type d'opération, par exemple :
/// `sync.registerHandler('create_post', (payload, save) async { ... })`.
class SyncService {
  SyncService(this._queue, {required this.canSync});

  final OfflineQueue _queue;

  /// Vrai si on peut envoyer (réseau présent, simulation hors ligne coupée).
  final bool Function() canSync;
  final _handlers = <String, SyncHandler>{};
  bool _flushing = false;

  void registerHandler(String type, SyncHandler handler) => _handlers[type] = handler;

  /// Met une opération en file puis tente de l'envoyer tout de suite.
  Future<void> enqueue(String id, String type, Map<String, dynamic> payload) async {
    await _queue.put(PendingOp(id: id, type: type, payload: payload, createdAt: DateTime.now()));
    unawaited(flush());
  }

  /// Retire une opération (ex. l'utilisateur abandonne un post en échec).
  Future<void> discard(String id) => _queue.remove(id);

  /// Envoie les opérations en attente, dans l'ordre. S'arrête à la première
  /// erreur réseau ou serveur (on réessaiera au retour du réseau).
  Future<void> flush() async {
    if (_flushing || !canSync()) return;
    _flushing = true;
    try {
      for (final op in await _queue.all()) {
        if (op.isFailed) continue;
        final handler = _handlers[op.type];
        if (handler == null) continue; // zone pas encore chargée : on garde l'opération
        if (!canSync()) break;
        final keepGoing = await _run(op, handler);
        if (!keepGoing) break;
      }
    } finally {
      _flushing = false;
    }
  }

  /// Exécute une opération. Retourne `false` s'il faut arrêter de vider la file.
  Future<bool> _run(PendingOp op, SyncHandler handler) async {
    var current = op;
    Future<void> save(Map<String, dynamic> payload) async {
      current = current.copyWith(payload: payload);
      await _queue.put(current);
    }

    try {
      await handler(current.payload, save);
      await _queue.remove(op.id); // succès (201 ou 200, OFF-16)
      return true;
    } on Failure catch (failure) {
      // Réseau, 401 et 5xx : on retentera (OFF-09). Le reste est définitif.
      final retry = failure is NetworkFailure ||
          failure is UnauthorizedFailure ||
          (failure is ServerFailure && failure.statusCode >= 500);
      await _queue.put(current.copyWith(
        attempts: current.attempts + 1,
        lastError: failure.toString(),
        status: retry ? PendingOpStatus.pending : PendingOpStatus.failed,
      ));
      return !retry;
    } catch (error) {
      await _queue.put(current.copyWith(
        attempts: current.attempts + 1,
        lastError: error.toString(),
        status: PendingOpStatus.failed,
      ));
      return true;
    }
  }
}
