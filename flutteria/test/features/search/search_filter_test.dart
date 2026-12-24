import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/location/location_providers.dart';
import 'package:flutteria/core/theme/preferences.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/features/search/domain/search_filter.dart';
import 'package:flutteria/features/search/presentation/providers/search_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Données réduites de maquettes/assets/data.js (vecteurs SEARCH-03 à SEARCH-06).
Spot _spot(String id, String title, List<String> tags, double lat, {SpotStatus status = SpotStatus.active}) => Spot(
  id: id,
  title: title,
  category: Category.cafe,
  location: GeoPosition(lat, 2.36),
  tags: tags,
  authorId: 'lea',
  status: status,
);

Post _post(String id, String spotId, {int likes = 0, int day = 1, bool hidden = false, List<String> tags = const [], String caption = ''}) =>
    Post(
      id: id,
      spotId: spotId,
      authorId: 'lea',
      media: [Media(type: MediaType.image, url: 'https://img/$id.jpg')],
      likeCount: likes,
      hidden: hidden,
      hashtags: tags,
      caption: caption,
      createdAt: DateTime.utc(2026, 12, day),
    );

final spots = [
  _spot('s1', 'Rooftop du Perchoir', ['rooftop', 'sunset'], 48.866),
  _spot('s2', 'Café Loustic', ['coffee', 'specialty'], 48.864),
  _spot('s7', 'Ten Belles', ['coffee', 'specialty'], 48.872),
  _spot('s8', 'Sacré-Cœur', ['sunset', 'view'], 48.886),
  _spot('s10', 'Café fusionné', ['coffee'], 48.867, status: SpotStatus.merged),
];

final posts = [
  _post('p1', 's1', likes: 842, day: 1, tags: ['#sunset']),
  _post('p12', 's1', likes: 10, day: 5),
  _post('p2', 's2', likes: 120, day: 2, caption: 'Le meilleur flat white'),
  _post('p17', 's2', likes: 3, day: 6, hidden: true),
  _post('p4', 's7', likes: 50, day: 3),
];

final users = [
  const AppUser(uid: 'me', displayName: 'Elias', handle: 'elias'),
  const AppUser(uid: 'lea', displayName: 'Léa Martin', handle: 'lea.explore'),
  const AppUser(uid: 'spam', displayName: 'Lea spam', handle: 'lea.spam', status: UserStatus.suspended),
];

SearchResults run(String q) => search(
  rawQuery: q,
  spots: spots,
  posts: posts,
  users: users,
  position: const GeoPosition(48.8674, 2.36),
  myUid: 'me',
);

void main() {
  test('moins de 2 caractères : aucun résultat (SEARCH-02)', () {
    expect(run(' c ').spots, isEmpty);
  });

  test('spots : accents ignorés, fusionnés exclus (SEARCH-03 : "cafe" → s2)', () {
    expect(run('cafe').spots.map((h) => h.spot.id), ['s2']);
    expect(run('ten').spots.map((h) => h.spot.id), ['s7']);
  });

  test('vignettes : 3 posts visibles les plus récents (SEARCH-03)', () {
    final s1 = run('rooftop').spots.single;
    expect(s1.thumbnails, ['https://img/p12.jpg', 'https://img/p1.jpg']);
    // p17 est masqué : s2 n'a que p2.
    expect(run('loustic').spots.single.thumbnails, ['https://img/p2.jpg']);
  });

  test('spots triés du plus proche au plus loin', () {
    expect(run('sunset').spots.map((h) => h.spot.id), ['s1', 's8']);
  });

  test('posts : légende ou hashtag, masqués exclus, plus aimés d\'abord (SEARCH-04)', () {
    expect(run('flat').posts.map((p) => p.id), ['p2']);
    expect(run('loustic').posts.map((p) => p.id), ['p2']);
    expect(run('#sunset').posts.map((p) => p.id), ['p1']);
  });

  test('utilisateurs : début du nom ou du pseudo, ni moi ni suspendus (SEARCH-05)', () {
    expect(run('lea').users.map((u) => u.uid), ['lea']);
    expect(run('eli').users, isEmpty);
  });

  test('tags : union spots + posts avec le nombre d\'usages (SEARCH-06)', () {
    final tags = run('sun').tags;
    expect(tags.single.tag, 'sunset');
    expect(tags.single.count, 3); // s1, s8 et p1
    expect(run('specialty').tags.single.count, 2);
  });

  test('#tag : seulement les tags, pas les utilisateurs', () {
    final r = run('#coffee');
    expect(r.spots.map((h) => h.spot.id), ['s2', 's7']);
    expect(r.users, isEmpty);
  });

  test('Explorer : posts visibles les plus aimés d\'abord (SEARCH-07)', () {
    expect(explorePosts(posts).map((p) => p.id), ['p1', 'p2', 'p4', 'p12']);
  });

  test('historique : sans doublon, plus récent en tête, 10 au plus (SEARCH-07)', () {
    var recent = <String>[];
    for (var i = 0; i < 12; i++) {
      recent = addRecentSearch(recent, 'q$i');
    }
    expect(recent.length, 10);
    expect(recent.first, 'q11');
    recent = addRecentSearch(['Café', 'canal'], 'cafe');
    expect(recent, ['cafe', 'canal']);
    expect(addRecentSearch(['a'], '  '), ['a']);
  });

  group('providers', () {
    Future<ProviderContainer> container() async {
      SharedPreferences.setMockInitialValues({'recentSearches': ['rooftop']});
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          allSpotsIncludingMergedProvider.overrideWithValue(AsyncData(spots)),
          postsFeedProvider.overrideWithValue(AsyncData(posts)),
          allUsersProvider.overrideWithValue(AsyncData(users)),
          currentUidProvider.overrideWithValue('me'),
          currentPositionProvider.overrideWithValue(const GeoPosition(48.8674, 2.36)),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('recentSearchesProvider : lu et écrit dans shared_preferences', () async {
      final c = await container();
      expect(c.read(recentSearchesProvider), ['rooftop']);
      await c.read(recentSearchesProvider.notifier).add('canal');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('recentSearches'), ['canal', 'rooftop']);
      await c.read(recentSearchesProvider.notifier).remove('rooftop');
      expect(c.read(recentSearchesProvider), ['canal']);
      await c.read(recentSearchesProvider.notifier).clear();
      expect(prefs.getStringList('recentSearches'), isEmpty);
    });

    test('searchResultsProvider suit la requête', () async {
      final c = await container();
      expect(c.read(searchResultsProvider).value!.spots, isEmpty);
      c.read(searchQueryProvider.notifier).set('café');
      expect(c.read(searchResultsProvider).value!.spots.map((h) => h.spot.id), ['s2']);
    });
  });
}
