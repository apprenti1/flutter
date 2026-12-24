import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';

/// Les onglets du profil (PROF-15, PROF-16). Signets : son propre profil seulement.
enum ProfileTab { posts, created, saved }

/// Onglet choisi, un par profil. Pas d'`autoDispose` : les Paramètres peuvent
/// choisir « Signets » juste avant d'ouvrir le profil (« Mes signets »).
class ProfileTabController extends Notifier<ProfileTab> {
  ProfileTabController(this.uid);

  final String uid;

  @override
  ProfileTab build() => ProfileTab.posts;

  void select(ProfileTab tab) => state = tab;
}

final profileTabProvider =
    NotifierProvider.family<ProfileTabController, ProfileTab, String>(ProfileTabController.new);

/// Spots créés par [uid], du plus récent au plus ancien (PROF-15).
final spotsCreatedProvider = Provider.autoDispose.family<AsyncValue<List<Spot>>, String>((ref, uid) {
  return ref.watch(allSpotsProvider).whenData((spots) {
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    return spots.where((s) => s.authorId == uid).toList()
      ..sort((a, b) => (b.createdAt ?? epoch).compareTo(a.createdAt ?? epoch));
  });
});

/// Mes signets (`users/{moi}/favorites`, FAV-06), convertis en spots.
/// Un signet vers un spot supprimé ou fusionné est ignoré.
final mySavedSpotsProvider = Provider.autoDispose<AsyncValue<List<Spot>>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const AsyncData([]);
  final spotsById = ref.watch(spotsByIdProvider);
  return ref.watch(_myFavoritesProvider(uid)).whenData(
    (favorites) => [
      for (final f in favorites)
        if (spotsById[f.spotId] case final spot? when !spot.isMerged) spot,
    ],
  );
});

final _myFavoritesProvider = StreamProvider.autoDispose.family<List<Favorite>, String>(
  (ref, uid) => ref.watch(favoriteRepositoryProvider).watchFavorites(uid),
);
