import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/api/api_client.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/data/datasources/collections.dart';
import 'package:flutteria/data/repositories/rating_repository_impl.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late FakeFirebaseFirestore db;
  late List<http.Request> requests;

  RatingRepositoryImpl repo(http.Response Function(http.Request) handler) {
    final api = ApiClient(
      tokenProvider: () async => 'jeton',
      baseUrl: 'http://api',
      httpClient: MockClient((req) async {
        requests.add(req);
        return handler(req);
      }),
    );
    return RatingRepositoryImpl(Collections(db), api);
  }

  setUp(() {
    db = FakeFirebaseFirestore();
    requests = [];
  });

  test('watchMyRating lit spots/{id}/ratings/{uid}.value, null sinon', () async {
    final r = repo((_) => http.Response('', 200));
    expect(await r.watchMyRating('s1', 'me').first, isNull);
    await db.doc('spots/s1/ratings/me').set({'value': 4});
    expect(await r.watchMyRating('s1', 'me').first, 4);
  });

  test('rate envoie PUT /spots/{id}/rating {value} et lit la réponse (NOTE-01)', () async {
    final r = repo((_) => http.Response(jsonEncode({'ratingCount': 4, 'ratingAverage': 4.3}), 200));
    final result = await r.rate('s1', 5);
    expect(result, const RatingResult(ratingCount: 4, ratingAverage: 4.3));
    expect(requests.single.method, 'PUT');
    expect(requests.single.url.toString(), 'http://api/spots/s1/rating');
    expect(jsonDecode(requests.single.body), {'value': 5});
    expect(requests.single.headers['Authorization'], 'Bearer jeton');
  });

  test('spot fusionné : 409 → ConflictFailure', () async {
    final r = repo((_) => http.Response.bytes(utf8.encode(jsonEncode({'detail': 'Spot fusionné'})), 409));
    expect(() => r.rate('s10', 3), throwsA(isA<ConflictFailure>()));
  });
}
