import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/like_repository.dart';
import '../datasources/collections.dart';
import '../dtos/social_dto.dart';

/// J'aime : le document `posts/{id}/likes/{uid}` existe si le post est aimé.
/// L'API l'écrit et met à jour `likeCount` dans une transaction (POST-09).
class LikeRepositoryImpl implements LikeRepository {
  LikeRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  @override
  Stream<bool> watchIsLiked(String postId, String uid) =>
      col.likes(postId).doc(uid).snapshots().map((doc) => doc.exists);

  @override
  Future<LikeResult> like(String postId) async =>
      SocialDto.likeResult(await api.put('/posts/$postId/like'));

  @override
  Future<LikeResult> unlike(String postId) async =>
      SocialDto.likeResult(await api.delete('/posts/$postId/like'));
}
