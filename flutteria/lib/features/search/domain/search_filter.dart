import '../../../domain/entities/entities.dart';
import '../../../domain/usecases/geo.dart';
import '../../../domain/usecases/search.dart';

/// Recherche côté app (décision 21, SEARCH-08) : Firestore n'a pas de
/// recherche plein texte, on filtre les spots, posts et profils déjà chargés.
/// Fonctions pures, testées sans Flutter ni Firebase.

/// Nombre minimal de caractères avant de chercher (SEARCH-02).
const searchMinChars = 2;

/// Un spot trouvé, avec sa distance et les vignettes de ses 3 derniers posts (SEARCH-03).
class SpotHit {
  const SpotHit(this.spot, this.distanceKm, this.thumbnails);
  final Spot spot;
  final double distanceKm;
  final List<String> thumbnails;
}

/// Un tag et son nombre d'usages (spots + posts, SEARCH-06).
class TagHit {
  const TagHit(this.tag, this.count);
  final String tag;
  final int count;
}

class SearchResults {
  const SearchResults({this.spots = const [], this.posts = const [], this.users = const [], this.tags = const []});

  final List<SpotHit> spots;
  final List<Post> posts;
  final List<AppUser> users;
  final List<TagHit> tags;

  static const empty = SearchResults();
}

/// Cherche [rawQuery] partout. Une requête `#tag` ne cherche que les tags.
///
/// - Spots : un mot du titre, de l'adresse ou un tag commence par la requête ;
///   fusionnés exclus ; triés du plus proche au plus loin.
/// - Posts : légende, hashtag ou nom du spot ; masqués exclus ; plus aimés d'abord.
/// - Utilisateurs : nom ou pseudo qui commence par la requête ; ni moi ni les suspendus.
/// - Tags : tags de spots et hashtags de posts qui contiennent la requête.
SearchResults search({
  required String rawQuery,
  required List<Spot> spots,
  required List<Post> posts,
  required List<AppUser> users,
  required GeoPosition position,
  String? myUid,
}) {
  final isTag = rawQuery.trim().startsWith('#');
  final q = normalizeForSearch(rawQuery.trim().replaceFirst('#', ''));
  if (q.length < searchMinChars) return SearchResults.empty;

  bool tagMatches(String tag) => normalizeForSearch(tag.replaceFirst('#', '')).startsWith(q);
  final activeSpots = spots.where((s) => !s.isMerged).toList();
  final spotsById = {for (final s in activeSpots) s.id: s};
  final visiblePosts = posts.where((p) => !p.hidden).toList();

  final foundSpots = activeSpots.where((s) {
    if (s.tags.any(tagMatches)) return true;
    return !isTag && (anyWordStartsWith(s.title, q) || anyWordStartsWith(s.address, q));
  });
  final foundPosts = visiblePosts.where((p) {
    if (p.hashtags.any(tagMatches)) return true;
    if (isTag) return false;
    final spotTitle = spotsById[p.spotId]?.title ?? '';
    return normalizeForSearch(p.caption).contains(q) || anyWordStartsWith(spotTitle, q);
  }).toList()
    ..sort((a, b) => b.likeCount.compareTo(a.likeCount));
  final foundUsers = isTag
      ? <AppUser>[]
      : users
            .where((u) => u.uid != myUid && !u.isSuspended)
            .where((u) => anyWordStartsWith(u.displayName, q) || normalizeForSearch(u.handle).startsWith(q))
            .toList();

  return SearchResults(
    spots: [
      for (final hit in spotsByDistance(foundSpots, position))
        SpotHit(hit.spot, hit.distanceKm, spotThumbnails(hit.spot.id, visiblePosts)),
    ],
    posts: foundPosts,
    users: foundUsers,
    tags: allTags(activeSpots, visiblePosts).where((t) => normalizeForSearch(t.tag).contains(q)).toList(),
  );
}

/// Vignettes des 3 posts visibles les plus récents du spot (SEARCH-03).
List<String> spotThumbnails(String spotId, List<Post> posts) {
  final ofSpot = posts.where((p) => p.spotId == spotId && p.thumbnailUrl != null).toList();
  final epoch = DateTime.fromMillisecondsSinceEpoch(0);
  ofSpot.sort((a, b) => (b.createdAt ?? epoch).compareTo(a.createdAt ?? epoch));
  return [for (final p in ofSpot.take(3)) p.thumbnailUrl!];
}

/// Union des tags de spots et des hashtags de posts, avec le nombre de
/// spots et de posts qui les portent, du plus utilisé au moins utilisé.
List<TagHit> allTags(List<Spot> spots, List<Post> posts) {
  final counts = <String, int>{};
  void add(String raw) {
    final tag = raw.replaceFirst('#', '').toLowerCase();
    if (tag.isNotEmpty) counts[tag] = (counts[tag] ?? 0) + 1;
  }

  for (final s in spots) {
    s.tags.toSet().forEach(add);
  }
  for (final p in posts) {
    p.hashtags.toSet().forEach(add);
  }
  final tags = [for (final e in counts.entries) TagHit(e.key, e.value)];
  tags.sort((a, b) => b.count != a.count ? b.count.compareTo(a.count) : a.tag.compareTo(b.tag));
  return tags;
}

/// Grille « Explorer » (champ vide, SEARCH-07) : posts visibles, les plus aimés d'abord.
List<Post> explorePosts(List<Post> posts) =>
    posts.where((p) => !p.hidden).toList()..sort((a, b) => b.likeCount.compareTo(a.likeCount));

/// Ajoute [query] en tête de l'historique : sans doublon (accents et casse
/// ignorés), 10 au plus (SEARCH-07).
List<String> addRecentSearch(List<String> recent, String query, {int max = 10}) {
  final value = query.trim();
  if (value.isEmpty) return recent;
  final key = normalizeForSearch(value);
  return [value, ...recent.where((r) => normalizeForSearch(r) != key)].take(max).toList();
}
