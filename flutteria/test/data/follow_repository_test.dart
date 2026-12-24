import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/api/api_client.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/data/datasources/collections.dart';
import 'package:flutteria/data/repositories/follow_repository_impl.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late FakeFirebaseFirestore db;
  late http.Request lastRequest;
  late int status;
  late Object? body;

  FollowRepositoryImpl repo() => FollowRepositoryImpl(
    Collections(db),
    ApiClient(
      baseUrl: 'https://api.test',
      tokenProvider: () async => 'tok',
      httpClient: MockClient((request) async {
        lastRequest = request;
        return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
      }),
    ),
  );

  setUp(() async {
    db = FakeFirebaseFirestore();
    status = 200;
    body = {'following': true, 'followerCount': 249};
    // Vecteur FOLLOW-05 : me suit lea, yanis et nina ; sarah suit me.
    Future<void> follow(String a, String b, int day) => db.collection('follows').doc('${a}_$b').set({
      'followerId': a,
      'followedId': b,
      'createdAt': Timestamp.fromDate(DateTime.utc(2026, 12, day)),
    });
    await follow('me', 'lea', 1);
    await follow('me', 'yanis', 3);
    await follow('me', 'nina', 2);
    await follow('sarah', 'me', 4);
  });

  test('watchIsFollowing lit le document follows/{a}_{b}', () async {
    expect(await repo().watchIsFollowing('me', 'lea').first, isTrue);
    expect(await repo().watchIsFollowing('me', 'sarah').first, isFalse);
  });

  test('watchFollowing : mes abonnements, plus récents d\'abord (FOLLOW-05 → 3)', () async {
    final list = await repo().watchFollowing('me').first;
    expect(list.map((f) => f.followedId), ['yanis', 'nina', 'lea']);
  });

  test('watchFollowers : mes abonnés', () async {
    final list = await repo().watchFollowers('me').first;
    expect(list.single.followerId, 'sarah');
  });

  test('follow → PUT /users/{uid}/follow (FOLLOW-01)', () async {
    final result = await repo().follow('sarah');
    expect(lastRequest.method, 'PUT');
    expect(lastRequest.url.path, '/users/sarah/follow');
    expect(result.following, isTrue);
    expect(result.followerCount, 249);
  });

  test('unfollow → DELETE /users/{uid}/follow', () async {
    body = {'following': false, 'followerCount': 247};
    final result = await repo().unfollow('lea');
    expect(lastRequest.method, 'DELETE');
    expect(result.following, isFalse);
    expect(result.followerCount, 247);
  });

  test('se suivre soi-même → ValidationFailure (422)', () async {
    status = 422;
    body = {'detail': 'Impossible de se suivre soi-même'};
    expect(repo().follow('me'), throwsA(isA<ValidationFailure>()));
  });
}
