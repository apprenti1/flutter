import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/api/api_client.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/data/datasources/collections.dart';
import 'package:flutteria/data/repositories/like_repository_impl.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiClient {}

void main() {
  late FakeFirebaseFirestore db;
  late _MockApi api;
  late LikeRepositoryImpl repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    api = _MockApi();
    repo = LikeRepositoryImpl(Collections(db), api);
  });

  test('watchIsLiked suit l\'existence de posts/{id}/likes/{uid}', () async {
    final likes = db.collection('posts').doc('p7').collection('likes');
    expect(await repo.watchIsLiked('p7', 'me').first, isFalse);
    await likes.doc('me').set({'createdAt': DateTime(2026)});
    expect(await repo.watchIsLiked('p7', 'me').first, isTrue);
    expect(await repo.watchIsLiked('p7', 'lea').first, isFalse);
  });

  test('like : PUT /posts/{id}/like → LikeResult (POST-09, vecteur p7 214 → 215)', () async {
    when(() => api.put(any(), body: any(named: 'body'))).thenAnswer((_) async => {'liked': true, 'likeCount': 215});
    expect(await repo.like('p7'), const LikeResult(liked: true, likeCount: 215));
    verify(() => api.put('/posts/p7/like')).called(1);
  });

  test('unlike : DELETE /posts/{id}/like → LikeResult', () async {
    when(() => api.delete(any(), body: any(named: 'body'))).thenAnswer((_) async => {'liked': false, 'likeCount': 214});
    expect(await repo.unlike('p7'), const LikeResult(liked: false, likeCount: 214));
    verify(() => api.delete('/posts/p7/like')).called(1);
  });

  test('post inconnu : la Failure de l\'API remonte telle quelle', () async {
    when(() => api.put(any(), body: any(named: 'body'))).thenThrow(const NotFoundFailure());
    expect(() => repo.like('nope'), throwsA(isA<NotFoundFailure>()));
  });
}
