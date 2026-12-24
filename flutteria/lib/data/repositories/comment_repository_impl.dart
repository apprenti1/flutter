import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/comment_repository.dart';
import '../datasources/collections.dart';
import '../dtos/read_helpers.dart';
import '../dtos/social_dto.dart';

/// Commentaires d'un post : lecture en temps réel dans Firestore,
/// écriture par l'API (le serveur met à jour `commentCount`, COM-10).
class CommentRepositoryImpl implements CommentRepository {
  CommentRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  @override
  Stream<List<Comment>> watch(String postId) => col
      .comments(postId)
      .orderBy('createdAt') // COM-06 : le plus ancien en premier
      .snapshots()
      .map((snap) => [for (final doc in snap.docs) SocialDto.comment(postId, doc)]);

  @override
  Future<String> add(String postId, String text) async {
    final json = await api.post('/posts/$postId/comments', body: {'text': text.trim()});
    return readString(readMap(json)['id']);
  }

  @override
  Future<void> delete(String postId, String commentId) =>
      api.delete('/posts/$postId/comments/$commentId');
}
