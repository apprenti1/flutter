import 'dart:convert';

import 'package:drift/drift.dart';

import 'app_database.dart';
import 'offline_queue.dart';
import 'pending_op.dart';

/// File persistée dans SQLite (mobile) : elle survit au redémarrage (OFF-11).
class DriftOfflineQueue implements OfflineQueue {
  DriftOfflineQueue(this._db);

  final AppDatabase _db;

  PendingOp _toOp(PendingOpRow row) => PendingOp(
    id: row.id,
    type: row.type,
    payload: Map<String, dynamic>.from(jsonDecode(row.payloadJson) as Map),
    createdAt: row.createdAt,
    attempts: row.attempts,
    lastError: row.lastError,
    status: row.status == 'failed' ? PendingOpStatus.failed : PendingOpStatus.pending,
  );

  SimpleSelectStatement<$PendingOpsTable, PendingOpRow> get _query =>
      _db.select(_db.pendingOps)..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);

  @override
  Future<void> put(PendingOp op) => _db.into(_db.pendingOps).insertOnConflictUpdate(
    PendingOpsCompanion.insert(
      id: op.id,
      type: op.type,
      payloadJson: op.payloadJson,
      createdAt: op.createdAt,
      attempts: Value(op.attempts),
      lastError: Value(op.lastError),
      status: Value(op.status.name),
    ),
  );

  @override
  Future<void> remove(String id) =>
      (_db.delete(_db.pendingOps)..where((t) => t.id.equals(id))).go();

  @override
  Future<List<PendingOp>> all() async => (await _query.get()).map(_toOp).toList();

  @override
  Stream<List<PendingOp>> watch() => _query.watch().map((rows) => rows.map(_toOp).toList());
}
