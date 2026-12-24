import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_providers.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/geo.dart';
import '../../../post/presentation/providers/post_providers.dart';

/// Filtre de catégorie de l'accueil (`null` = Tout).
class FeedCategoryNotifier extends Notifier<Category?> {
  @override
  Category? build() => null;

  /// Toucher la catégorie active la désélectionne.
  void toggle(Category? category) => state = state == category ? null : category;
}

final feedCategoryProvider = NotifierProvider<FeedCategoryNotifier, Category?>(FeedCategoryNotifier.new);

/// Liste d'ids comparée par valeur : la liste du fil ne se reconstruit pas
/// quand un post change (J'aime, commentaire), seulement quand l'ordre change.
class PostIds {
  const PostIds(this.ids);

  final List<String> ids;

  @override
  bool operator ==(Object other) =>
      other is PostIds && other.ids.length == ids.length && _sameOrder(other.ids);

  bool _sameOrder(List<String> others) {
    for (var i = 0; i < ids.length; i++) {
      if (ids[i] != others[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(ids);
}

/// Posts de l'accueil (FEED-08) filtrés par catégorie du spot, les posts en
/// attente d'envoi en tête (OFF-10).
final feedPostIdsProvider = Provider<AsyncValue<PostIds>>((ref) {
  final category = ref.watch(feedCategoryProvider);
  final spots = ref.watch(spotsByIdProvider);
  final pending = ref.watch(pendingPostsProvider).values;
  return ref.watch(postsFeedProvider).whenData((posts) {
    bool keep(Post p) => category == null || spots[p.spotId]?.category == category;
    final online = posts.where((p) => !pending.any((q) => q.id == p.id));
    return PostIds([
      for (final p in [...pending, ...online])
        if (keep(p)) p.id,
    ]);
  });
});

/// Immersif : les posts avec vidéo d'abord, puis les plus récents (maquette).
final immersivePostIdsProvider = Provider<AsyncValue<PostIds>>((ref) {
  return ref.watch(postsFeedProvider).whenData((posts) {
    final sorted = [...posts]..sort((a, b) {
      if (a.hasVideo != b.hasVideo) return a.hasVideo ? -1 : 1;
      return (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0));
    });
    return PostIds([for (final p in sorted) p.id]);
  });
});

/// Uids que je suis (colonne de droite : on ne suggère pas ceux-là).
/// Erreur de lecture → ensemble vide (la suggestion reste utilisable).
final myFollowingIdsProvider = StreamProvider.autoDispose<Set<String>>((ref) {
  final me = ref.watch(currentUidProvider);
  if (me == null) return Stream.value(const {});
  return ref.watch(followRepositoryProvider).watchFollowing(me).map((list) => {for (final f in list) f.followedId});
});

/// « Spots populaires près de vous » : à moins de 3 km, avec des posts,
/// les plus notés d'abord (maquette `suggestedSpots`), 5 au plus.
final suggestedSpotsProvider = Provider.autoDispose<List<({Spot spot, double km})>>((ref) {
  final spots = ref.watch(allSpotsProvider).value ?? const <Spot>[];
  final here = ref.watch(currentPositionProvider);
  final near = [
    for (final s in spots)
      if (s.postCount > 0) (spot: s, km: haversineKm(here, s.location)),
  ].where((e) => e.km <= 3).toList()
    ..sort((a, b) => b.spot.ratingCount.compareTo(a.spot.ratingCount));
  return near.take(5).toList();
});

/// « Suggestions pour vous » : comptes actifs que je ne suis pas, 4 au plus.
final suggestedPeopleProvider = Provider.autoDispose<List<AppUser>>((ref) {
  final me = ref.watch(currentUidProvider);
  final following = ref.watch(myFollowingIdsProvider).value ?? const <String>{};
  final users = ref.watch(allUsersProvider).value ?? const <AppUser>[];
  return users.where((u) => u.uid != me && !u.isSuspended && !following.contains(u.uid)).take(4).toList();
});
