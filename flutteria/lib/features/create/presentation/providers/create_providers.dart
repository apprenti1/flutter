import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_providers.dart';
import '../../../../core/offline/offline_providers.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';
import '../../data/create_post_payload.dart';
import '../../data/create_post_sync.dart';
import 'create_notifier.dart';
import 'create_validation.dart';

export 'create_notifier.dart';
export 'create_state.dart';
export 'create_validation.dart';

/// Providers dérivés de l'assistant : chacun ne recalcule (et ne fait
/// reconstruire) que ce qui dépend de lui.

/// Spots actifs chargés (vide pendant le chargement).
final _spotsProvider = Provider.autoDispose<List<Spot>>((ref) => ref.watch(allSpotsProvider).value ?? const []);

/// Liste de l'étape 3 : proches triés par distance, ou résultats de recherche.
final spotChoicesProvider = Provider.autoDispose<AsyncValue<List<SpotDistance>>>((ref) {
  final query = ref.watch(createPostProvider.select((s) => s.spotQuery));
  final position = ref.watch(currentPositionProvider);
  return ref.watch(allSpotsProvider).whenData((spots) => spotChoices(spots, position, query));
});

/// Spots à 50 m ou moins de la position du nouveau spot (anti-doublon).
final duplicatesProvider = Provider.autoDispose<List<SpotDistance>>((ref) {
  final form = ref.watch(createPostProvider.select((s) => s.newSpot));
  return duplicatesFor(form, ref.watch(_spotsProvider));
});

/// Erreurs du nouveau spot, recalculées à chaque frappe (validation en temps réel).
final newSpotIssuesProvider = Provider.autoDispose<Set<NewSpotIssue>>((ref) {
  final form = ref.watch(createPostProvider.select((s) => s.newSpot));
  return validateNewSpot(form, ref.watch(_spotsProvider));
});

/// L'étape courante est-elle valide (bouton « Suivant » / « Publier ») ?
final canLeaveStepProvider = Provider.autoDispose<bool>((ref) {
  final state = ref.watch(createPostProvider);
  return canLeaveStep(state, state.step, ref.watch(_spotsProvider));
});

/// Suggestions d'adresse (`/geocode/search`), pour le texte déjà « debouncé ».
final addressSuggestionsProvider = FutureProvider.autoDispose.family<List<Place>, ({String query, String lang})>((
  ref,
  args,
) {
  if (args.query.length < 2) return Future.value(const []);
  return ref.watch(geocodeRepositoryProvider).search(args.query, lang: args.lang);
});

/// Posts créés hors ligne, encore dans la file d'envoi (OFF-10), pour que le
/// fil puisse les afficher avec le badge « En attente de synchro ».
/// Leurs médias déjà envoyés ont une URL ; les autres ont une URL vide
/// (`NetworkMedia` affiche alors son icône de repli).
final pendingCreatedPostsProvider = Provider<List<Post>>((ref) {
  final me = ref.watch(currentUserProvider).value;
  final uid = ref.watch(currentUidProvider) ?? '';
  final ops = ref.watch(pendingOpsProvider).value ?? const [];
  return [
    for (final op in ops)
      if (op.type == createPostOpType) _pendingPost(CreatePostPayload.fromJson(op.payload), uid, me, op.createdAt),
  ];
});

/// Noms des spots créés hors ligne (pas encore dans Firestore), pour que la
/// carte d'un post en attente affiche quand même le nom de son spot.
final pendingSpotTitlesProvider = Provider<Map<String, String>>((ref) {
  final ops = ref.watch(pendingOpsProvider).value ?? const [];
  return {
    for (final op in ops)
      if (op.type == createPostOpType) op.payload['spotId'] as String: op.payload['spotTitle'] as String? ?? '',
  };
});

Post _pendingPost(CreatePostPayload p, String uid, AppUser? me, DateTime createdAt) => Post(
  id: p.postId,
  spotId: p.spotId,
  authorId: uid,
  authorName: me?.label ?? '',
  authorAvatarUrl: me?.avatarUrl,
  media: [for (final m in p.media) m.uploaded ?? Media(type: m.isVideo ? MediaType.video : MediaType.image, url: '')],
  caption: p.caption,
  hashtags: extractHashtags(p.caption),
  createdAt: createdAt,
  pendingSync: true,
);
