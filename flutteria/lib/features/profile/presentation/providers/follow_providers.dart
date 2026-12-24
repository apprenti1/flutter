import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';

/// Suis-je abonné à [uid] ? Lecture temps réel de `follows/{moi}_{uid}`.
final _isFollowingStreamProvider = StreamProvider.autoDispose.family<bool, String>((ref, uid) {
  final me = ref.watch(currentUidProvider);
  if (me == null || me == uid) return Stream.value(false);
  return ref.watch(followRepositoryProvider).watchIsFollowing(me, uid);
});

/// Choix local de l'utilisateur, appliqué tout de suite (mise à jour
/// optimiste, FOLLOW-04) : on n'attend pas la réponse de l'API pour changer
/// le bouton et le compteur d'abonnés.
class FollowOverride {
  const FollowOverride({required this.following, required this.followerCount});
  final bool following;
  final int followerCount;
}

/// Un contrôleur par utilisateur affiché (`.family`) : seul le bouton de cet
/// utilisateur se reconstruit quand on appuie dessus.
class FollowController extends Notifier<FollowOverride?> {
  FollowController(this.uid);

  final String uid;

  /// `null` = pas de choix local : on suit Firestore.
  @override
  FollowOverride? build() => null;

  /// Bascule l'abonnement à partir de l'état affiché ([following], [count]),
  /// passé par le bouton : le contrôleur ne peut pas relire les providers
  /// qui dépendent de lui (Riverpod l'interdit). En cas d'erreur, on revient
  /// à l'état d'avant et l'erreur remonte à l'écran (SnackBar traduite).
  Future<FollowResult> toggle({required bool following, required int count}) async {
    final before = state;
    state = FollowOverride(
      following: !following,
      followerCount: (count + (following ? -1 : 1)).clamp(0, 1 << 31),
    );
    final repo = ref.read(followRepositoryProvider);
    try {
      final result = following ? await repo.unfollow(uid) : await repo.follow(uid);
      // La réponse de l'API fait foi pour le compteur.
      state = FollowOverride(following: result.following, followerCount: result.followerCount);
      return result;
    } catch (_) {
      state = before;
      rethrow;
    }
  }
}

final followControllerProvider =
    NotifierProvider.autoDispose.family<FollowController, FollowOverride?, String>(FollowController.new);

/// État affiché du bouton : le choix local s'il existe, sinon Firestore.
final isFollowingProvider = Provider.autoDispose.family<AsyncValue<bool>, String>((ref, uid) {
  final local = ref.watch(followControllerProvider(uid).select((o) => o?.following));
  if (local != null) return AsyncData(local);
  return ref.watch(_isFollowingStreamProvider(uid));
});

/// Nombre d'abonnés affiché : le compteur local (optimiste) ou celui du profil.
final followerCountProvider = Provider.autoDispose.family<int, String>((ref, uid) {
  final local = ref.watch(followControllerProvider(uid).select((o) => o?.followerCount));
  return local ?? ref.watch(userProvider(uid).select((u) => u.value?.followerCount ?? 0));
});

/// Abonnés de [uid] (liste ouverte depuis les statistiques, FOLLOW-06).
final followersProvider = StreamProvider.autoDispose.family<List<Follow>, String>(
  (ref, uid) => ref.watch(followRepositoryProvider).watchFollowers(uid),
);

/// Abonnements de [uid].
final followingProvider = StreamProvider.autoDispose.family<List<Follow>, String>(
  (ref, uid) => ref.watch(followRepositoryProvider).watchFollowing(uid),
);
