import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/data/datasources/collections.dart';
import 'package:flutteria/data/repositories/notification_repository_impl.dart';
import 'package:flutteria/domain/entities/entities.dart';

void main() {
  late FakeFirebaseFirestore db;
  late NotificationRepositoryImpl repo;

  setUp(() async {
    db = FakeFirebaseFirestore();
    repo = NotificationRepositoryImpl(Collections(db));
    final col = db.collection('users').doc('me').collection('notifications');
    Future<void> add(String id, String type, bool read, int hour) => col.doc(id).set({
      'type': type,
      'actorId': 'lea',
      'postId': 'p1',
      'read': read,
      'createdAt': Timestamp.fromDate(DateTime.utc(2026, 12, 10, hour)),
    });
    await add('n1', 'like', false, 10);
    await add('n2', 'comment', false, 9);
    await add('n3', 'follow', true, 11);
    await add('n9', 'unknown_type', false, 12);
  });

  test('watch : plus récentes d\'abord, type inconnu ignoré', () async {
    final list = await repo.watch('me').first;
    expect(list.map((n) => n.id), ['n3', 'n1', 'n2']);
    expect(list.first.type, NotificationType.follow);
  });

  test('watchUnreadCount compte les non lues (NOTIF-06)', () async {
    expect(await repo.watchUnreadCount('me').first, 3);
  });

  test('markRead passe une notification à read = true', () async {
    await repo.markRead('me', 'n1');
    final doc = await db.collection('users').doc('me').collection('notifications').doc('n1').get();
    expect(doc.data()!['read'], isTrue);
  });

  test('markAllRead : toutes lues, pastille à 0 (NOTIF-07)', () async {
    await repo.markAllRead('me');
    expect(await repo.watchUnreadCount('me').first, 0);
    // Sans non lues, rien à écrire : pas d'erreur.
    await repo.markAllRead('me');
  });
}
