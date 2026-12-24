import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../errors/failure.dart';

/// Fonction qui donne le jeton Firebase courant (ou `null` si déconnecté).
typedef TokenProvider = Future<String?> Function();

/// Client HTTP de l'API FastAPI : JSON, jeton Bearer et erreurs typées.
///
/// Toutes les écritures (posts, spots, J'aime…) passent par ici ; les lectures
/// se font directement dans Firestore.
class ApiClient {
  ApiClient({
    required TokenProvider tokenProvider,
    http.Client? httpClient,
    String? baseUrl,
    Duration? timeout,
  }) : _token = tokenProvider,
       _http = httpClient ?? http.Client(),
       _baseUrl = baseUrl ?? AppConfig.apiUrl,
       _timeout = timeout ?? AppConfig.httpTimeout;

  final TokenProvider _token;
  final http.Client _http;
  final String _baseUrl;
  final Duration _timeout;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<dynamic> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<dynamic> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<dynamic> delete(String path, {Object? body}) =>
      _send('DELETE', path, body: body);

  /// Envoi d'un fichier en multipart (champ `file`), depuis des octets :
  /// fonctionne pareil sur le web et sur mobile.
  Future<dynamic> uploadFile(
    String path, {
    required List<int> bytes,
    required String filename,
    Map<String, String> fields = const {},
  }) async {
    final request = http.MultipartRequest('POST', _uri(path))
      ..headers.addAll(await _headers(hasBody: false))
      ..fields.addAll(fields)
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename));
    return _run(() async => http.Response.fromStream(await _http.send(request)));
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$_baseUrl$path');
    return query == null ? uri : uri.replace(queryParameters: query);
  }

  /// En-têtes communs (API-01, AUTH-22).
  Future<Map<String, String>> _headers({required bool hasBody}) async {
    final token = await _token();
    return {
      'Accept': 'application/json',
      if (hasBody) 'Content-Type': 'application/json; charset=utf-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
  }) async {
    final request = http.Request(method, _uri(path, query))
      ..headers.addAll(await _headers(hasBody: body != null));
    if (body != null) request.body = jsonEncode(body);
    return _run(() async => http.Response.fromStream(await _http.send(request)));
  }

  /// Exécute la requête avec un délai maximal et convertit le résultat.
  Future<dynamic> _run(Future<http.Response> Function() call) async {
    final http.Response response;
    try {
      response = await call().timeout(_timeout);
    } on TimeoutException {
      throw const NetworkFailure();
    } on http.ClientException {
      throw const NetworkFailure();
    }
    return decodeResponse(response);
  }

  /// Réponse → JSON (2xx) ou [Failure] (API-02, API-03, API-06, API-14).
  static dynamic decodeResponse(http.Response response) {
    final status = response.statusCode;
    final body = _tryDecode(response);
    if (status >= 200 && status < 300) return body;

    // Le corps d'erreur peut être du HTML (nginx) : on ne s'y fie que s'il
    // s'agit d'un objet JSON.
    final map = body is Map ? body : const {};
    final detail = map['detail'];
    final code = map['code'];
    switch (status) {
      case 401:
        throw const UnauthorizedFailure();
      case 403:
        if (code == 'suspended') throw const SuspendedFailure();
        throw ForbiddenFailure(code: code as String?, message: detail?.toString());
      case 404:
        throw NotFoundFailure(detail is String ? detail : null);
      case 409:
        throw ConflictFailure(detail is String ? detail : 'Conflict');
      case 400 || 422:
        throw ValidationFailure(validationMessage(detail));
      default:
        throw ServerFailure(status);
    }
  }

  /// Message d'une erreur 400/422 (API-04).
  static String validationMessage(Object? detail) {
    if (detail is String) return detail;
    if (detail is List) {
      return detail
          .map((e) => e is Map ? e['msg']?.toString() ?? '' : e.toString())
          .where((m) => m.isNotEmpty)
          .join('\n');
    }
    return 'Invalid request';
  }

  static dynamic _tryDecode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      return null;
    }
  }
}
