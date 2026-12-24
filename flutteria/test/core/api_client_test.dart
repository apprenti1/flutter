import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/api/api_client.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late http.Request last;

  ApiClient client(int status, Object? body, {String? token = 'tok', bool raw = false}) => ApiClient(
    baseUrl: 'https://api.test',
    tokenProvider: () async => token,
    httpClient: MockClient((request) async {
      last = request;
      final text = body == null ? '' : (raw ? body as String : jsonEncode(body));
      return http.Response.bytes(utf8.encode(text), status);
    }),
  );

  test('en-têtes et corps JSON (API-01, AUTH-22)', () async {
    final json = await client(201, {'id': 'x'}).post('/spots', body: {'title': 'Café'});
    expect(json, {'id': 'x'});
    expect(last.method, 'POST');
    expect(last.url.toString(), 'https://api.test/spots');
    expect(last.headers['Authorization'], 'Bearer tok');
    expect(last.headers['Accept'], 'application/json');
    expect(last.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(last.body), {'title': 'Café'});
  });

  test('pas de jeton → pas d\'en-tête Authorization', () async {
    await client(200, [], token: null).get('/geocode/search', query: {'q': 'abc'});
    expect(last.headers.containsKey('Authorization'), isFalse);
    expect(last.url.queryParameters['q'], 'abc');
  });

  test('204 → null (API-02)', () async {
    expect(await client(204, null).delete('/posts/p1'), isNull);
  });

  group('statut → Failure (API-03, API-14)', () {
    Future<Object> failureOf(int status, Object? body, {bool raw = false}) async {
      try {
        await client(status, body, raw: raw).get('/x');
      } catch (e) {
        return e;
      }
      throw StateError('aucune erreur');
    }

    test('401, 403, 404, 409', () async {
      expect(await failureOf(401, {'detail': 'x'}), isA<UnauthorizedFailure>());
      expect(await failureOf(403, {'detail': 'x', 'code': 'not_owner'}),
          isA<ForbiddenFailure>().having((f) => f.code, 'code', 'not_owner'));
      expect(await failureOf(403, {'detail': 'Compte suspendu', 'code': 'suspended'}), isA<SuspendedFailure>());
      expect(await failureOf(404, {'detail': 'Spot introuvable'}), isA<NotFoundFailure>());
      expect(await failureOf(409, {'detail': 'Pseudo pris'}),
          isA<ConflictFailure>().having((f) => f.message, 'message', 'Pseudo pris'));
    });

    test('422 : message chaîne ou liste (API-04)', () async {
      expect(await failureOf(422, {'detail': 'Vidéo trop longue (60 s maximum)'}),
          isA<ValidationFailure>().having((f) => f.message, 'message', contains('60 s')));
      expect(await failureOf(422, {'detail': [{'msg': 'a'}, {'msg': 'b'}]}),
          isA<ValidationFailure>().having((f) => f.message, 'message', 'a\nb'));
      expect(await failureOf(400, {'other': 1}),
          isA<ValidationFailure>().having((f) => f.message, 'message', 'Invalid request'));
    });

    test('corps HTML de nginx → Failure, jamais FormatException (API-06)', () async {
      expect(await failureOf(413, '<html>413</html>', raw: true),
          isA<ServerFailure>().having((f) => f.statusCode, 'status', 413));
      expect(await failureOf(502, '<html>Bad gateway</html>', raw: true), isA<ServerFailure>());
    });
  });

  test('erreur réseau → NetworkFailure (API-05)', () async {
    final api = ApiClient(
      baseUrl: 'https://api.test',
      tokenProvider: () async => null,
      httpClient: MockClient((_) => throw http.ClientException('down')),
    );
    expect(() => api.get('/health'), throwsA(isA<NetworkFailure>()));
  });

  test('délai dépassé → NetworkFailure', () async {
    final api = ApiClient(
      baseUrl: 'https://api.test',
      tokenProvider: () async => null,
      timeout: const Duration(milliseconds: 10),
      httpClient: MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('{}', 200);
      }),
    );
    expect(() => api.get('/health'), throwsA(isA<NetworkFailure>()));
  });

  test('uploadFile en multipart (champ file)', () async {
    final json = await client(201, {'url': 'u', 'type': 'image'})
        .uploadFile('/media', bytes: [1, 2, 3], filename: 'a.jpg', fields: {'durationSec': '5'});
    expect(json, {'url': 'u', 'type': 'image'});
    expect(last.headers['Content-Type'], startsWith('multipart/form-data'));
    expect(last.headers['Authorization'], 'Bearer tok');
  });
}
