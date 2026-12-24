import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/rating_repository.dart';
import '../datasources/collections.dart';

/// TODO(zone B · Spots & carte) : implémenter (`spots/{id}/ratings/{uid}.value`,
/// `PUT /spots/{id}/rating`, `SocialDto.ratingResult`).
class RatingRepositoryImpl implements RatingRepository {
  RatingRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  @override
  Stream<int?> watchMyRating(String spotId, String uid) =>
      throw UnimplementedError('Zone B : RatingRepository.watchMyRating');

  @override
  Future<RatingResult> rate(String spotId, int value) =>
      throw UnimplementedError('Zone B : RatingRepository.rate');
}
