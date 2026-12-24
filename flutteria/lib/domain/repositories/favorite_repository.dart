import '../entities/entities.dart';

/// Signets de spots, écrits directement dans Firestore (FAV-01, zone B).
abstract interface class FavoriteRepository {
  /// `createdAt` décroissant (FAV-06).
  Stream<List<Favorite>> watchFavorites(String uid);

  Stream<bool> watchIsFavorite(String uid, String spotId);

  /// Ajoute ou retire le signet (FAV-03). Retourne le nouvel état.
  Future<bool> toggle(String uid, String spotId);
}
