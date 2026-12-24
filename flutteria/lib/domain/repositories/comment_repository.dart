import '../entities/entities.dart';

/// Commentaires d'un post (zone A).
abstract interface class CommentRepository {
  /// `createdAt` croissant (COM-06).
  Stream<List<Comment>> watch(String postId);

  /// `POST /posts/{id}/comments` → id.
  Future<String> add(String postId, String text);

  /// `DELETE /posts/{pid}/comments/{cid}`.
  Future<void> delete(String postId, String commentId);
}
