import 'package:flutter/foundation.dart';

import '../api/api_client.dart';

/// Enregistre le jeton FCM de ce téléphone auprès de l'API
/// (`PUT /me/devices/{token}`), pour que le serveur sache où envoyer les push.
class DeviceTokenApi {
  const DeviceTokenApi(this._api);

  final ApiClient _api;

  /// android, ios ou web (champ `platform` du document users/{uid}/devices/{token}).
  static String get platform => kIsWeb
      ? 'web'
      : defaultTargetPlatform == TargetPlatform.iOS
      ? 'ios'
      : 'android';

  Future<void> register(String token) =>
      _api.put('/me/devices/${Uri.encodeComponent(token)}', body: {'platform': platform});

  Future<void> unregister(String token) => _api.delete('/me/devices/${Uri.encodeComponent(token)}');
}
