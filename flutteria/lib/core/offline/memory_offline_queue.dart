import 'dart:async';

import 'offline_queue.dart';
import 'pending_op.dart';

/// File en mémoire : sur le web (pas de SQLite) et dans les tests.
/// Elle est perdue au rechargement de la page.
class MemoryOfflineQueue implements OfflineQueue {
  final _ops = <String, PendingOp>{};
  final _controller = StreamController<List<PendingOp>>.broadcast();

  List<PendingOp> _sorted() =>
      _ops.values.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  void _emit() => _controller.add(_sorted());

  @override
  Future<void> put(PendingOp op) async {
    _ops[op.id] = op;
    _emit();
  }

  @override
  Future<void> remove(String id) async {
    _ops.remove(id);
    _emit();
  }

  @override
  Future<List<PendingOp>> all() async => _sorted();

  @override
  Stream<List<PendingOp>> watch() async* {
    yield _sorted();
    yield* _controller.stream;
  }
}
