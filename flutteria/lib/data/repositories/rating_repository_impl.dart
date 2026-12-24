import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/rating_repository.dart';
import '../datasources/collections.dart';
import '../dtos/read_helpers.dart';
import '../dtos/social_dto.dart';

/// Notes des spots : lecture de `spots/{id}/ratings/{uid}` dans Firestore,
/// écriture par l'API (`PUT /spots/{id}/rating`), qui recalcule la moyenne et
/// la répartition dans une transaction (NOTE-07, NOTE-12).
class RatingRepositoryImpl implements RatingRepository {
  RatingRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  @override
  Stream<int?> watchMyRating(String spotId, String uid) => col
      .ratings(spotId)
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists ? readInt(doc.data()?['value']) : null);

  @override
  Future<RatingResult> rate(String spotId, int value) async {
    final json = await api.put('/spots/$spotId/rating', body: {'value': value});
    return SocialDto.ratingResult(json);
  }
}
