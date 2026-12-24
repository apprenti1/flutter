import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import 'post_providers.dart';

// ============================================================================
// J'aime, signet du spot, note rapide, abonnement et commentaires.
//
// Les écritures passent par l'API (sauf le signet, écrit dans Firestore) :
// on affiche tout de suite la valeur attendue (« optimiste »), puis celle du
// serveur ; Firestore reprend la main 2 s plus tard. En cas d'erreur, on
// revient à l'état réel et l'écran affiche le message traduit.
// ============================================================================

/// Valeurs optimistes par id (post, spot ou utilisateur), en attendant Firestore.
class Overrides<T> extends Notifier<Map<String, T>> {
  final _timers = <String, Timer>{};

  @override
  Map<String, T> build() {
    ref.onDispose(() {
      for (final t in _timers.values) {
        t.cancel();
      }
    });
    return const {};
  }

  void set(String id, T value) {
    _timers.remove(id)?.cancel();
    state = {...state, id: value};
  }

  void clear(String id) {
    _timers.remove(id)?.cancel();
    state = {...state}..remove(id);
  }

  /// Rend la main au flux Firestore après [delay] (le temps qu'il se mette à jour).
  void clearLater(String id, [Duration delay = const Duration(seconds: 2)]) {
    _timers.remove(id)?.cancel();
    _timers[id] = Timer(delay, () => clear(id));
  }
}

// ---------- J'aime ----------

/// État affiché du bouton J'aime et du compteur.
class LikeView {
  const LikeView({required this.liked, required this.count});

  final bool liked;
  final int count;

  @override
  bool operator ==(Object other) => other is LikeView && other.liked == liked && other.count == count;

  @override
  int get hashCode => Object.hash(liked, count);
}

/// `true` si j'ai aimé ce post (`posts/{id}/likes/{uid}` existe).
final isLikedProvider = StreamProvider.autoDispose.family<bool, String>((ref, postId) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(false);
  return ref.watch(likeRepositoryProvider).watchIsLiked(postId, uid);
});

final likeOverridesProvider =
    NotifierProvider<Overrides<LikeView>, Map<String, LikeView>>(Overrides<LikeView>.new);

final likeViewProvider = Provider.autoDispose.family<LikeView, String>((ref, postId) {
  final optimistic = ref.watch(likeOverridesProvider.select((m) => m[postId]));
  if (optimistic != null) return optimistic;
  return LikeView(
    liked: ref.watch(isLikedProvider(postId)).value ?? false,
    count: ref.watch(postByIdProvider(postId).select((p) => p?.likeCount ?? 0)),
  );
});

// ---------- Signet du spot (FAV-07 : c'est le SPOT qui est enregistré) ----------

final isFavoriteProvider = StreamProvider.autoDispose.family<bool, String>((ref, spotId) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(false);
  return ref.watch(favoriteRepositoryProvider).watchIsFavorite(uid, spotId);
});

final favoriteOverridesProvider =
    NotifierProvider<Overrides<bool>, Map<String, bool>>(Overrides<bool>.new);

final favoriteViewProvider = Provider.autoDispose.family<bool, String>((ref, spotId) {
  final optimistic = ref.watch(favoriteOverridesProvider.select((m) => m[spotId]));
  return optimistic ?? ref.watch(isFavoriteProvider(spotId)).value ?? false;
});

// ---------- Note rapide du spot ----------

final myRatingProvider = StreamProvider.autoDispose.family<int?, String>((ref, spotId) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(ratingRepositoryProvider).watchMyRating(spotId, uid);
});

final ratingOverridesProvider = NotifierProvider<Overrides<int>, Map<String, int>>(Overrides<int>.new);

/// Ma note du spot (0 = pas encore noté).
final myRatingViewProvider = Provider.autoDispose.family<int, String>((ref, spotId) {
  final optimistic = ref.watch(ratingOverridesProvider.select((m) => m[spotId]));
  return optimistic ?? ref.watch(myRatingProvider(spotId)).value ?? 0;
});

// ---------- Abonnement ----------

final isFollowingProvider = StreamProvider.autoDispose.family<bool, String>((ref, uid) {
  final me = ref.watch(currentUidProvider);
  if (me == null || me == uid) return Stream.value(false);
  return ref.watch(followRepositoryProvider).watchIsFollowing(me, uid);
});

final followOverridesProvider =
    NotifierProvider<Overrides<bool>, Map<String, bool>>(Overrides<bool>.new);

final followViewProvider = Provider.autoDispose.family<bool, String>((ref, uid) {
  final optimistic = ref.watch(followOverridesProvider.select((m) => m[uid]));
  return optimistic ?? ref.watch(isFollowingProvider(uid)).value ?? false;
});

// ---------- Commentaires ----------

/// Commentaires d'un post, du plus ancien au plus récent (COM-06).
final commentsProvider = StreamProvider.autoDispose.family<List<Comment>, String>(
  (ref, postId) => ref.watch(commentRepositoryProvider).watch(postId),
);

// ---------- Actions ----------

/// Toutes les actions sur un post, regroupées pour être appelées depuis
/// n'importe quel widget : `ref.read(postActionsProvider).toggleLike(id)`.
/// Chaque méthode lève une `Failure` en cas d'échec (l'écran l'affiche).
class PostActions {
  PostActions(this._ref);

  final Ref _ref;

  /// Bouton ♥ : bascule J'aime / retrait (FEED-11).
  Future<void> toggleLike(String postId) {
    final current = _ref.read(likeViewProvider(postId));
    return _setLike(postId, liked: !current.liked, current: current);
  }

  /// Double-tap : aime seulement, jamais de retrait. Déjà aimé → aucun appel.
  Future<void> likeOnly(String postId) async {
    final current = _ref.read(likeViewProvider(postId));
    if (current.liked) return;
    await _setLike(postId, liked: true, current: current);
  }

  Future<void> _setLike(String postId, {required bool liked, required LikeView current}) async {
    final overrides = _ref.read(likeOverridesProvider.notifier);
    final count = math.max(0, current.count + (liked ? 1 : -1));
    overrides.set(postId, LikeView(liked: liked, count: count));
    try {
      final repo = _ref.read(likeRepositoryProvider);
      final result = liked ? await repo.like(postId) : await repo.unlike(postId);
      overrides.set(postId, LikeView(liked: result.liked, count: result.likeCount));
      overrides.clearLater(postId);
    } catch (_) {
      overrides.clear(postId);
      rethrow;
    }
  }

  /// Signet du spot. Retourne le nouvel état (pour le toast).
  Future<bool> toggleFavorite(String spotId) async {
    final uid = _ref.read(currentUidProvider);
    if (uid == null) return false;
    final overrides = _ref.read(favoriteOverridesProvider.notifier);
    overrides.set(spotId, !_ref.read(favoriteViewProvider(spotId)));
    try {
      final saved = await _ref.read(favoriteRepositoryProvider).toggle(uid, spotId);
      overrides.set(spotId, saved);
      overrides.clearLater(spotId);
      return saved;
    } catch (_) {
      overrides.clear(spotId);
      rethrow;
    }
  }

  /// Note de 1 à 5 sur le spot du post (`PUT /spots/{id}/rating`).
  Future<void> rate(String spotId, int value) async {
    final overrides = _ref.read(ratingOverridesProvider.notifier);
    overrides.set(spotId, value);
    try {
      await _ref.read(ratingRepositoryProvider).rate(spotId, value);
      overrides.clearLater(spotId);
    } catch (_) {
      overrides.clear(spotId);
      rethrow;
    }
  }

  /// S'abonner / se désabonner. Retourne le nouvel état.
  Future<bool> toggleFollow(String uid) async {
    final overrides = _ref.read(followOverridesProvider.notifier);
    final follow = !_ref.read(followViewProvider(uid));
    overrides.set(uid, follow);
    try {
      final repo = _ref.read(followRepositoryProvider);
      final result = follow ? await repo.follow(uid) : await repo.unfollow(uid);
      overrides.set(uid, result.following);
      overrides.clearLater(uid);
      return result.following;
    } catch (_) {
      overrides.clear(uid);
      rethrow;
    }
  }

  Future<String> addComment(String postId, String text) =>
      _ref.read(commentRepositoryProvider).add(postId, text.trim());

  Future<void> deleteComment(String postId, String commentId) =>
      _ref.read(commentRepositoryProvider).delete(postId, commentId);

  Future<ReportResult> report(ReportDraft draft) => _ref.read(reportRepositoryProvider).report(draft);

  Future<void> deletePost(String postId) => _ref.read(postRepositoryProvider).delete(postId);

  Future<void> updateCaption(String postId, String caption) =>
      _ref.read(postRepositoryProvider).updateCaption(postId, caption.trim());

  /// Partage dans une conversation existante, ou avec une personne (la
  /// conversation 1-à-1 est créée ou retrouvée par l'API). Retourne son id.
  Future<String> sendToConversation({
    String? conversationId,
    String? userId,
    required MessageDraft message,
  }) async {
    final repo = _ref.read(conversationRepositoryProvider);
    final id = conversationId ?? await repo.create([userId!]);
    await repo.send(id, message);
    return id;
  }
}

final postActionsProvider = Provider<PostActions>(PostActions.new);
