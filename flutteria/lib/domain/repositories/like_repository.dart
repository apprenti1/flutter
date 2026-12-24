import '../entities/entities.dart';

/// J'aime sur les posts (zone A).
abstract interface class LikeRepository {
  /// `true` si `posts/{postId}/likes/{uid}` existe.
  Stream<bool> watchIsLiked(String postId, String uid);

  /// `PUT /posts/{id}/like` (idempotent).
  Future<LikeResult> like(String postId);

  /// `DELETE /posts/{id}/like` (idempotent).
  Future<LikeResult> unlike(String postId);
}
