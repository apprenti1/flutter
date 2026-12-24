import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/api/api_client.dart';
import 'package:flutteria/data/datasources/collections.dart';
import 'package:flutteria/data/repositories/post_repository_impl.dart';
import 'package:flutteria/data/repositories/spot_repository_impl.dart';
import 'package:flutteria/data/repositories/user_repository_impl.dart';
import 'package:flutteria/domain/entities/entities.dart';

void main() {
  late FakeFirebaseFirestore db;
  late Collections col;
  final api = ApiClient(tokenProvider: () async => null, baseUrl: 'http://unused');

  setUp(() async {
    db = FakeFirebaseFirestore();
    col = Collections(db);
    await db.collection('spots').doc('s1').set({
      'title': 'Rooftop du Perchoir',
      'category': 'viewpoint',
      'location': {'lat': 48.8656, 'lng': 2.3803},
      'tags': ['rooftop', 'sunset'],
      'authorId': 'lea',
      'ratingCount': 128,
      'ratingSum': 602,
      'ratingAverage': 4.7,
      'ratingHistogram': {'5': 100, '4': 28},
      'postCount': 2,
      'status': 'active',
      'createdAt': Timestamp.fromDate(DateTime.utc(2026, 10, 9)),
    });
    await db.collection('spots').doc('s10').set({
      'title': 'République', 'category': 'street_art', 'location': const GeoPoint(48.8676, 2.3631),
      'authorId': 'yanis', 'status': 'merged', 'mergedInto': 's6',
    });
    Future<void> post(String id, String spotId, bool hidden, int day) => db.collection('posts').doc(id).set({
      'spotId': spotId,
      'authorId': 'lea',
      'media': [
        {'type': 'video', 'url': 'https://x/v.mp4', 'posterUrl': 'https://x/p.jpg', 'durationSec': 5},
      ],
      'caption': 'Coucher #sunset',
      'hashtags': ['sunset'],
      'likeCount': 842,
      'hidden': hidden,
      'createdAt': Timestamp.fromDate(DateTime.utc(2026, 12, day)),
    });
    await post('p1', 's1', false, 9);
    await post('p12', 's1', false, 10);
    await post('p17', 's1', true, 11);
    await db.collection('users').doc('me').set({
      'displayName': 'Elias', 'handle': 'elias', 'role': 'admin', 'followingCount': 3,
    });
  });

  test('SpotRepository : lecture et mapping (§2.6)', () async {
    final spots = await SpotRepositoryImpl(col, api).watchAll().first;
    final s1 = spots.firstWhere((s) => s.id == 's1');
    expect(s1.category, Category.viewpoint);
    expect(s1.location, const GeoPosition(48.8656, 2.3803));
    expect(s1.ratingHistogram, {5: 100, 4: 28});
    expect(s1.createdAt!.toUtc(), DateTime.utc(2026, 10, 9));
    final s10 = spots.firstWhere((s) => s.id == 's10');
    expect(s10.isMerged, isTrue);
    expect(s10.mergedInto, 's6');
    expect(s10.location.lat, 48.8676);
    expect(await SpotRepositoryImpl(col, api).watch('absent').first, isNull);
  });

  test('PostRepository : fil sans les posts masqués, du plus récent (FEED-08, SEC-15)', () async {
    final repo = PostRepositoryImpl(col, api);
    final feed = await repo.watchFeed().first;
    expect(feed.map((p) => p.id), ['p12', 'p1']);
    expect(feed.first.media.single.isVideo, isTrue);
    expect(feed.first.thumbnailUrl, 'https://x/p.jpg');
    expect((await repo.watchBySpot('s1').first).map((p) => p.id), ['p12', 'p1']);
    expect((await repo.watchByAuthor('lea', includeHidden: true).first), hasLength(3));
    expect((await repo.watchByAuthor('lea').first), hasLength(2));
  });

  test('UserRepository : profil et mise à jour directe (PROF-13)', () async {
    final repo = UserRepositoryImpl(col, api);
    final me = await repo.watch('me').first;
    expect(me!.isModerator, isTrue);
    expect(me.label, 'elias');
    await repo.updateProfile('me', bio: '  Cafés ☕  ');
    expect((await db.collection('users').doc('me').get()).data()!['bio'], 'Cafés ☕');
    expect((await db.collection('users').doc('me').get()).data()!['role'], 'admin');
  });
}
