import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_providers.dart';
import '../../../../core/theme/preferences.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/search_filter.dart';

/// Onglets des résultats (SEARCH-01).
enum SearchTab { spots, posts, users, tags }

/// Requête appliquée (après le délai de 300 ms de la saisie, SEARCH-02).
/// Elle reste quand on change d'onglet de résultats.
class SearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQuery, String>(SearchQuery.new);

class SearchTabController extends Notifier<SearchTab> {
  @override
  SearchTab build() => SearchTab.spots;

  void select(SearchTab tab) => state = tab;
}

final searchTabProvider = NotifierProvider<SearchTabController, SearchTab>(SearchTabController.new);

/// Recherches récentes, gardées sur l'appareil (shared_preferences, SEARCH-07).
class RecentSearches extends Notifier<List<String>> {
  static const _key = 'recentSearches';

  @override
  List<String> build() => ref.watch(sharedPreferencesProvider).getStringList(_key) ?? const [];

  Future<void> add(String query) => _save(addRecentSearch(state, query));

  Future<void> remove(String query) => _save(state.where((q) => q != query).toList());

  Future<void> clear() => _save(const []);

  Future<void> _save(List<String> list) async {
    state = list;
    await ref.read(sharedPreferencesProvider).setStringList(_key, list);
  }
}

final recentSearchesProvider = NotifierProvider<RecentSearches, List<String>>(RecentSearches.new);

/// Résultats de la requête courante. Chargement tant que spots, posts et
/// profils ne sont pas arrivés ; erreur si l'un d'eux échoue.
final searchResultsProvider = Provider<AsyncValue<SearchResults>>((ref) {
  final query = ref.watch(searchQueryProvider);
  final spots = ref.watch(allSpotsProvider);
  final posts = ref.watch(postsFeedProvider);
  final users = ref.watch(allUsersProvider);
  for (final value in [spots, posts, users]) {
    if (value.hasError) return AsyncError(value.error!, value.stackTrace ?? StackTrace.empty);
  }
  if (!spots.hasValue || !posts.hasValue || !users.hasValue) return const AsyncLoading();
  return AsyncData(
    search(
      rawQuery: query,
      spots: spots.requireValue,
      posts: posts.requireValue,
      users: users.requireValue,
      position: ref.watch(currentPositionProvider),
      myUid: ref.watch(currentUidProvider),
    ),
  );
});

/// Grille « Explorer » du champ vide.
final exploreProvider = Provider<AsyncValue<List<Post>>>(
  (ref) => ref.watch(postsFeedProvider).whenData(explorePosts),
);
