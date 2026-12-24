import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/core/offline/memory_offline_queue.dart';
import 'package:flutteria/core/offline/pending_op.dart';
import 'package:flutteria/core/offline/sync_service.dart';

void main() {
  late MemoryOfflineQueue queue;
  late bool online;
  late SyncService sync;

  setUp(() {
    queue = MemoryOfflineQueue();
    online = true;
    sync = SyncService(queue, canSync: () => online);
  });

  Future<void> add(String id, {String type = 'create_post', int minute = 0}) => queue.put(PendingOp(
    id: id,
    type: type,
    payload: {'id': id},
    createdAt: DateTime(2026, 1, 1, 12, minute),
  ));

  test('succès : l\'opération sort de la file, dans l\'ordre (OFF-16)', () async {
    final sent = <String>[];
    sync.registerHandler('create_post', (payload, _) async => sent.add(payload['id'] as String));
    await add('b', minute: 2);
    await add('a', minute: 1);
    await sync.flush();
    expect(sent, ['a', 'b']);
    expect(await queue.all(), isEmpty);
  });

  test('hors ligne : rien n\'est envoyé', () async {
    var calls = 0;
    sync.registerHandler('create_post', (_, _) async => calls++);
    await add('a');
    online = false;
    await sync.flush();
    expect(calls, 0);
    expect(await queue.all(), hasLength(1));
  });

  test('erreur réseau : on garde, attempts + 1, et on s\'arrête (OFF-09)', () async {
    sync.registerHandler('create_post', (_, _) async => throw const NetworkFailure());
    await add('a', minute: 1);
    await add('b', minute: 2);
    await sync.flush();
    final ops = await queue.all();
    expect(ops, hasLength(2));
    expect(ops.first.attempts, 1);
    expect(ops.first.status, PendingOpStatus.pending);
    expect(ops.last.attempts, 0); // pas tenté : la file s'est arrêtée
  });

  test('422 ou compte suspendu : failed, plus de nouvel essai (OFF-09, OFF-19)', () async {
    var calls = 0;
    sync.registerHandler('create_post', (_, _) async {
      calls++;
      throw const SuspendedFailure();
    });
    await add('a');
    await sync.flush();
    await sync.flush();
    expect(calls, 1);
    expect((await queue.all()).single.isFailed, isTrue);
  });

  test('le handler peut mémoriser une étape (OFF-15)', () async {
    var fail = true;
    sync.registerHandler('create_post', (payload, save) async {
      if (payload['uploaded'] != true) await save({...payload, 'uploaded': true});
      if (fail) throw const ServerFailure(502);
    });
    await add('a');
    await sync.flush();
    expect((await queue.all()).single.payload['uploaded'], isTrue);
    fail = false;
    await sync.flush();
    expect(await queue.all(), isEmpty);
  });

  test('type sans handler : gardé pour plus tard', () async {
    await add('a', type: 'unknown');
    await sync.flush();
    expect(await queue.all(), hasLength(1));
  });

  test('enqueue puis watch', () async {
    sync.registerHandler('create_post', (_, _) async {});
    online = false;
    await sync.enqueue('p1', 'create_post', {'id': 'p1'});
    expect((await queue.watch().first).single.id, 'p1');
  });
}
