import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/data/datasources/collections.dart';
import 'package:flutteria/data/repositories/favorite_repository_impl.dart';

void main() {
  late FakeFirebaseFirestore db;
  late FavoriteRepositoryImpl repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = FavoriteRepositoryImpl(Collections(db));
  });

  test('toggle ajoute puis retire le signet (FAV-03, FAV-09)', () async {
    expect(await repo.toggle('me', 's1'), isTrue);
    final doc = await db.doc('users/me/favorites/s1').get();
    expect(doc.exists, isTrue);
    expect(doc.data()!['spotId'], 's1');
    expect(doc.data()!.keys, containsAll(['spotId', 'createdAt']));

    expect(await repo.toggle('me', 's1'), isFalse);
    expect((await db.doc('users/me/favorites/s1').get()).exists, isFalse);
  });

  test('watchIsFavorite suit le document en temps réel', () async {
    final states = <bool>[];
    final sub = repo.watchIsFavorite('me', 's2').listen(states.add);
    await pumpEventQueue();
    await repo.toggle('me', 's2');
    await pumpEventQueue();
    await repo.toggle('me', 's2');
    await pumpEventQueue();
    await sub.cancel();
    expect(states, [false, true, false]);
  });

  test('watchFavorites : du plus récent au plus ancien (FAV-06)', () async {
    final fav = db.collection('users/me/favorites');
    await fav.doc('s3').set({'spotId': 's3', 'createdAt': DateTime.utc(2026, 1, 1)});
    await fav.doc('s4').set({'spotId': 's4', 'createdAt': DateTime.utc(2026, 3, 1)});
    await fav.doc('s11').set({'spotId': 's11', 'createdAt': DateTime.utc(2026, 2, 1)});
    final list = await repo.watchFavorites('me').first;
    expect(list.map((f) => f.spotId), ['s4', 's11', 's3']);
  });
}
