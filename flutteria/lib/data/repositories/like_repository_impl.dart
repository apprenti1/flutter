import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/like_repository.dart';
import '../datasources/collections.dart';

/// TODO(zone A · Fil & posts) : implémenter (document `posts/{id}/likes/{uid}`,
/// `PUT`/`DELETE /posts/{id}/like`, `SocialDto.likeResult`).
class LikeRepositoryImpl implements LikeRepository {
  LikeRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  @override
  Stream<bool> watchIsLiked(String postId, String uid) =>
      throw UnimplementedError('Zone A : LikeRepository.watchIsLiked');

  @override
  Future<LikeResult> like(String postId) =>
      throw UnimplementedError('Zone A : LikeRepository.like');

  @override
  Future<LikeResult> unlike(String postId) =>
      throw UnimplementedError('Zone A : LikeRepository.unlike');
}
