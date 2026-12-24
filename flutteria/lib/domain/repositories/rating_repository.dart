import '../entities/entities.dart';

/// Notes 1 à 5 des spots (zone B).
abstract interface class RatingRepository {
  /// Note de [uid] sur [spotId], ou `null`.
  Stream<int?> watchMyRating(String spotId, String uid);

  /// `PUT /spots/{id}/rating`.
  Future<RatingResult> rate(String spotId, int value);
}
