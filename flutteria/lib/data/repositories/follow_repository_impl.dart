import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/follow_repository.dart';
import '../datasources/collections.dart';

/// TODO(zone D · Personnes) : implémenter (`follows/{a}_{b}`,
/// `PUT`/`DELETE /users/{uid}/follow`, `SocialDto.follow`/`followResult`).
class FollowRepositoryImpl implements FollowRepository {
  FollowRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  @override
  Stream<bool> watchIsFollowing(String followerId, String followedId) =>
      throw UnimplementedError('Zone D : FollowRepository.watchIsFollowing');

  @override
  Stream<List<Follow>> watchFollowers(String uid) =>
      throw UnimplementedError('Zone D : FollowRepository.watchFollowers');

  @override
  Stream<List<Follow>> watchFollowing(String uid) =>
      throw UnimplementedError('Zone D : FollowRepository.watchFollowing');

  @override
  Future<FollowResult> follow(String uid) =>
      throw UnimplementedError('Zone D : FollowRepository.follow');

  @override
  Future<FollowResult> unfollow(String uid) =>
      throw UnimplementedError('Zone D : FollowRepository.unfollow');
}
