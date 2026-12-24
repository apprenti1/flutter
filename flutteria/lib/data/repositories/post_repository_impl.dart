import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/collections.dart';
import '../dtos/post_dto.dart';

class PostRepositoryImpl implements PostRepository {
  PostRepositoryImpl(this._col, this._api);

  final Collections _col;
  final ApiClient _api;

  List<Post> _toPosts(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map(PostDto.fromFirestore).toList();

  @override
  Stream<List<Post>> watchFeed({int limit = 100}) => _col.posts
      .where('hidden', isEqualTo: false) // SEC-15 : toujours ce filtre côté utilisateur
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map(_toPosts);

  @override
  Stream<Post?> watch(String postId) => _col.posts.doc(postId).snapshots().map(
    (doc) => doc.exists ? PostDto.fromFirestore(doc) : null,
  );

  @override
  Stream<List<Post>> watchBySpot(String spotId) => _col.posts
      .where('spotId', isEqualTo: spotId)
      .where('hidden', isEqualTo: false)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(_toPosts);

  @override
  Stream<List<Post>> watchByAuthor(String uid, {bool includeHidden = false}) {
    Query<Map<String, dynamic>> query = _col.posts.where('authorId', isEqualTo: uid);
    if (!includeHidden) query = query.where('hidden', isEqualTo: false);
    return query.orderBy('createdAt', descending: true).snapshots().map(_toPosts);
  }

  @override
  Stream<List<Post>> watchAllIncludingHidden({int limit = 500}) => _col.posts
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map(_toPosts);

  @override
  Future<String> create(PostDraft draft) async {
    final json = await _api.post('/posts', body: draft.toJson());
    // Le serveur renvoie le spot final (spot fusionné entre-temps, OFF-18).
    return (json as Map?)?['spotId'] as String? ?? draft.spotId;
  }

  @override
  Future<void> updateCaption(String postId, String caption) =>
      _api.patch('/posts/$postId', body: {'caption': caption});

  @override
  Future<void> delete(String postId) => _api.delete('/posts/$postId');
}
