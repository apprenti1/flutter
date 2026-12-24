import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_providers.dart';
import '../../../../core/offline/offline_providers.dart';
import '../../../../core/offline/pending_op.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/geo.dart';

// ============================================================================
// Lectures partagées par le fil, l'Immersif et la page Post.
// Chaque widget lit UN post par son id (`livePostProvider(id)`) et ne garde
// que le champ qu'il affiche avec `.select(...)` : un J'aime ne reconstruit
// que le bouton et le compteur (FEED-04).
// ============================================================================

/// Posts du fil indexés par id : une seule requête Firestore pour tout le fil.
final feedPostsByIdProvider = Provider<Map<String, Post>>((ref) {
  final posts = ref.watch(postsFeedProvider).value ?? const <Post>[];
  return {for (final p in posts) p.id: p};
});

/// Posts créés hors ligne, encore dans la file d'envoi (OFF-10).
///
/// La zone Création met en file une opération `create_post` dont le payload
/// contient au moins `id`, `spotId`, `caption` et `media` (voir docs/requests/A.md).
final pendingPostsProvider = Provider<Map<String, Post>>((ref) {
  final ops = ref.watch(pendingOpsProvider).value ?? const <PendingOp>[];
  final me = ref.watch(currentUserProvider).value;
  final result = <String, Post>{};
  for (final op in ops.where((o) => o.type == 'create_post')) {
    final post = postFromPendingOp(op, me);
    if (post != null) result[post.id] = post;
  }
  return result;
});

/// Construit un post « en attente » à partir d'une opération de la file.
/// Tolérant : un payload incomplet donne `null` (rien n'est affiché).
Post? postFromPendingOp(PendingOp op, AppUser? me) {
  final p = op.payload;
  final draft = p['post'] is Map ? Map<String, dynamic>.from(p['post'] as Map) : p;
  final spotId = draft['spotId'] ?? (draft['spot'] is Map ? (draft['spot'] as Map)['id'] : null);
  if (spotId is! String) return null;
  final media = [
    for (final m in (draft['media'] as List? ?? const []))
      if (m is Map) Media.fromJson(Map<String, dynamic>.from(m)),
  ];
  return Post(
    id: draft['id'] as String? ?? op.id,
    spotId: spotId,
    authorId: me?.uid ?? '',
    authorName: me?.label ?? '',
    authorAvatarUrl: me?.avatarUrl,
    media: media,
    caption: draft['caption'] as String? ?? '',
    createdAt: op.createdAt,
    pendingSync: true,
  );
}

/// Un post, où qu'il soit : file d'envoi, fil déjà chargé, ou lecture
/// Firestore dédiée (lien profond, post d'un spot). `null` = supprimé.
final livePostProvider = Provider.autoDispose.family<AsyncValue<Post?>, String>((ref, id) {
  final pending = ref.watch(pendingPostsProvider.select((m) => m[id]));
  if (pending != null) return AsyncData(pending);
  final fromFeed = ref.watch(feedPostsByIdProvider.select((m) => m[id]));
  if (fromFeed != null) return AsyncData(fromFeed);
  return ref.watch(postProvider(id));
});

/// Lecture synchrone d'un post déjà chargé (les sous-widgets d'une carte).
final postByIdProvider = Provider.autoDispose.family<Post?, String>(
  (ref, id) => ref.watch(livePostProvider(id)).value,
);

/// Profils indexés par uid (pseudo et avatar à jour des auteurs).
final usersByIdProvider = Provider<Map<String, AppUser>>((ref) {
  final users = ref.watch(allUsersProvider).value ?? const <AppUser>[];
  return {for (final u in users) u.uid: u};
});

/// Ce qu'on affiche d'un auteur : son profil s'il est chargé, sinon les
/// champs recopiés dans le post (`authorName`, `authorAvatarUrl`).
class AuthorView {
  const AuthorView({required this.uid, required this.label, this.avatarUrl});

  final String uid;
  final String label;
  final String? avatarUrl;

  @override
  bool operator ==(Object other) =>
      other is AuthorView && other.uid == uid && other.label == label && other.avatarUrl == avatarUrl;

  @override
  int get hashCode => Object.hash(uid, label, avatarUrl);
}

final authorOfPostProvider = Provider.autoDispose.family<AuthorView?, String>((ref, postId) {
  final post = ref.watch(postByIdProvider(postId));
  if (post == null) return null;
  final user = ref.watch(usersByIdProvider.select((m) => m[post.authorId]));
  return AuthorView(
    uid: post.authorId,
    label: user?.label ?? post.authorName,
    avatarUrl: user?.avatarUrl ?? post.authorAvatarUrl,
  );
});

/// Distance en km entre l'utilisateur et un spot (GEO-05), `null` si inconnu.
final spotDistanceKmProvider = Provider.autoDispose.family<double?, String>((ref, spotId) {
  final spot = ref.watch(spotsByIdProvider.select((m) => m[spotId]));
  if (spot == null) return null;
  return haversineKm(ref.watch(currentPositionProvider), spot.location);
});

/// Médias d'un post, comparés par valeur : le carrousel (et ses vidéos) ne se
/// reconstruit pas quand seul le compteur de J'aime change.
class MediaList {
  const MediaList(this.items);

  final List<Media> items;

  @override
  bool operator ==(Object other) => other is MediaList && const ListEquality<Media>().equals(other.items, items);

  @override
  int get hashCode => const ListEquality<Media>().hash(items);
}

final postMediaProvider = Provider.autoDispose.family<MediaList, String>(
  (ref, postId) => MediaList(ref.watch(postByIdProvider(postId).select((p) => p?.media)) ?? const []),
);
