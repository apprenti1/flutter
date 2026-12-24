import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_providers.dart';
import '../../../../data/providers.dart';
import '../../../../domain/usecases/usecases.dart';

// ============================================================================
// Page Spot : signet, note, distance, posts.
// Chaque valeur a son provider `.family` (par spot) : quand on touche le signet
// ou une étoile, seul le widget qui lit ce provider se reconstruit (FEED-04).
// Ces providers servent aussi aux autres zones (fil, Immersif) via cet import.
// ============================================================================

/// `true` si le spot est dans mes signets (temps réel, cache Firestore compris).
final isFavoriteProvider = StreamProvider.autoDispose.family<bool, String>((ref, spotId) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(false);
  return ref.watch(favoriteRepositoryProvider).watchIsFavorite(uid, spotId);
});

/// Bascule le signet d'un spot (FAV-03). Retourne le nouvel état.
final toggleFavoriteProvider = Provider<Future<bool> Function(String spotId)>((ref) {
  return (spotId) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return false;
    return ref.read(favoriteRepositoryProvider).toggle(uid, spotId);
  };
});

/// Ma note enregistrée sur un spot (1 à 5), `null` si je n'ai pas noté.
final savedRatingProvider = StreamProvider.autoDispose.family<int?, String>((ref, spotId) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(ratingRepositoryProvider).watchMyRating(spotId, uid);
});

/// Note optimiste : la valeur touchée s'affiche tout de suite, avant la
/// réponse de l'API ; en cas d'erreur, on revient à la note enregistrée.
class MyRatingController extends Notifier<int?> {
  MyRatingController(this.spotId);

  final String spotId;

  /// `null` = aucune note en cours d'envoi : on affiche la note enregistrée.
  @override
  int? build() => null;

  /// Envoie la note ; relance l'erreur pour que l'écran l'affiche.
  Future<void> rate(int value) async {
    final previous = state;
    state = value;
    try {
      await ref.read(ratingRepositoryProvider).rate(spotId, value);
    } catch (_) {
      state = previous;
      rethrow;
    }
  }
}

final myRatingControllerProvider =
    NotifierProvider.autoDispose.family<MyRatingController, int?, String>(MyRatingController.new);

/// Note affichée dans « Votre note » : l'optimiste si elle existe, sinon l'enregistrée.
final myRatingProvider = Provider.autoDispose.family<int?, String>((ref, spotId) {
  return ref.watch(myRatingControllerProvider(spotId)) ?? ref.watch(savedRatingProvider(spotId)).value;
});

/// Distance (km) entre ma position et le spot.
final spotDistanceProvider = Provider.autoDispose.family<double?, String>((ref, spotId) {
  final spot = ref.watch(spotProvider(spotId)).value;
  if (spot == null) return null;
  return haversineKm(ref.watch(currentPositionProvider), spot.location);
});

/// Peut-on modifier le spot directement (créateur ou modérateur, ROLE-03) ?
/// Sinon l'écran propose « Proposer une modification ».
final canEditSpotProvider = Provider.autoDispose.family<bool, String>((ref, spotId) {
  final spot = ref.watch(spotProvider(spotId)).value;
  final me = ref.watch(currentUserProvider).value;
  return spot != null && canEditSpot(me, spot);
});

/// Ai-je une proposition de modification en attente sur ce spot ? (bandeau)
final myPendingSuggestionProvider = StreamProvider.autoDispose.family<bool, String>((ref, spotId) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(false);
  return ref.watch(suggestionRepositoryProvider).watchMyPendingFor(spotId, uid);
});
