import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/api/api_client.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/data/datasources/collections.dart';
import 'package:flutteria/data/repositories/suggestion_repository_impl.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<http.Request> requests;

  SuggestionRepositoryImpl repo(int status, Object body) {
    requests = [];
    final api = ApiClient(
      tokenProvider: () async => 'jeton',
      baseUrl: 'http://api',
      httpClient: MockClient((req) async {
        requests.add(req);
        return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
      }),
    );
    return SuggestionRepositoryImpl(Collections(FakeFirebaseFirestore()), api);
  }

  test('submit : POST /spots/{id}/suggestions avec changes et raison trimée (MOD-01)', () async {
    final r = repo(201, {'id': 'e9'});
    final id = await r.submit('s1', {'category': 'restaurant'}, '  la façade a changé ');
    expect(id, 'e9');
    expect(requests.single.method, 'POST');
    expect(requests.single.url.path, '/spots/s1/suggestions');
    expect(jsonDecode(requests.single.body), {
      'changes': {'category': 'restaurant'},
      'reason': 'la façade a changé',
    });
  });

  test('une proposition déjà en attente : 409 → ConflictFailure avec le message', () async {
    final r = repo(409, {'detail': 'Une proposition est déjà en attente'});
    await expectLater(
      r.submit('s1', {'title': 'abc'}, 'raison'),
      throwsA(isA<ConflictFailure>().having((f) => f.message, 'message', contains('attente'))),
    );
  });

  test("l'utilisateur peut modifier lui-même : 400 → ValidationFailure", () async {
    final r = repo(400, {'detail': 'Modifiez directement'});
    await expectLater(r.submit('s1', {'title': 'abc'}, 'raison'), throwsA(isA<ValidationFailure>()));
  });
}
