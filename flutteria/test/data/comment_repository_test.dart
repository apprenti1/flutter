import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/api/api_client.dart';
import 'package:flutteria/data/datasources/collections.dart';
import 'package:flutteria/data/repositories/comment_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiClient {}

void main() {
  late FakeFirebaseFirestore db;
  late _MockApi api;
  late CommentRepositoryImpl repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    api = _MockApi();
    repo = CommentRepositoryImpl(Collections(db), api);
  });

  Future<void> addComment(String id, String text, DateTime at) =>
      db.collection('posts').doc('p1').collection('comments').doc(id).set({
        'text': text,
        'authorId': 'lea',
        'authorName': 'lea.explore',
        'mentions': ['me'],
        'createdAt': Timestamp.fromDate(at),
      });

  test('watch : commentaires du plus ancien au plus récent (COM-06)', () async {
    await addComment('c2', 'deuxième', DateTime(2026, 12, 10, 12));
    await addComment('c1', 'premier', DateTime(2026, 12, 10, 9));
    final list = await repo.watch('p1').first;
    expect(list.map((c) => c.id), ['c1', 'c2']);
    expect(list.first.postId, 'p1');
    expect(list.first.authorName, 'lea.explore');
    expect(list.first.mentions, ['me']);
    expect(list.first.createdAt, DateTime(2026, 12, 10, 9));
  });

  test('add : POST /posts/{id}/comments avec le texte trimé, renvoie l\'id (COM-08)', () async {
    when(() => api.post(any(), body: any(named: 'body'))).thenAnswer((_) async => {'id': 'c9'});
    final id = await repo.add('p1', '  Trop beau  ');
    expect(id, 'c9');
    verify(() => api.post('/posts/p1/comments', body: {'text': 'Trop beau'})).called(1);
  });

  test('delete : DELETE /posts/{pid}/comments/{cid} (COM-11)', () async {
    when(() => api.delete(any(), body: any(named: 'body'))).thenAnswer((_) async => null);
    await repo.delete('p1', 'c1');
    verify(() => api.delete('/posts/p1/comments/c1')).called(1);
  });
}
