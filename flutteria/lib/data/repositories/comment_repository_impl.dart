import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/comment_repository.dart';
import '../datasources/collections.dart';

/// TODO(zone A · Fil & posts) : implémenter (lecture `posts/{id}/comments`
/// par `createdAt` croissant avec `SocialDto.comment`, écritures par l'API).
class CommentRepositoryImpl implements CommentRepository {
  CommentRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  @override
  Stream<List<Comment>> watch(String postId) =>
      throw UnimplementedError('Zone A : CommentRepository.watch');

  @override
  Future<String> add(String postId, String text) =>
      throw UnimplementedError('Zone A : CommentRepository.add (POST /posts/{id}/comments)');

  @override
  Future<void> delete(String postId, String commentId) =>
      throw UnimplementedError('Zone A : CommentRepository.delete');
}
