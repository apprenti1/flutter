import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/api/api_client.dart';
import 'package:flutteria/core/notifications/device_token_api.dart';
import 'package:flutteria/core/notifications/push_providers.dart';
import 'package:flutteria/core/theme/preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> makeContainer() async {
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('openConversationIdProvider suit le chemin affiché', () async {
    final container = await makeContainer();
    expect(container.read(openConversationIdProvider), isNull);
    container.read(currentPathProvider.notifier).set('/messages/dm_lea_me');
    expect(container.read(openConversationIdProvider), 'dm_lea_me');
    container.read(currentPathProvider.notifier).set('/search/post/p1');
    expect(container.read(openConversationIdProvider), isNull);
  });

  test('pushEnabledProvider : activé par défaut et mémorisé', () async {
    final container = await makeContainer();
    expect(container.read(pushEnabledProvider), isTrue);
    await container.read(pushEnabledProvider.notifier).set(false);
    expect(container.read(pushEnabledProvider), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(PushEnabledNotifier.prefsKey), isFalse);
  });

  test('DeviceTokenApi appelle PUT et DELETE /me/devices/{token}', () async {
    final calls = <http.Request>[];
    final api = ApiClient(
      tokenProvider: () async => 'id-token',
      baseUrl: 'https://api.test',
      httpClient: MockClient((request) async {
        calls.add(request);
        return http.Response('', 204);
      }),
    );
    final devices = DeviceTokenApi(api);
    await devices.register('abc:def');
    await devices.unregister('abc:def');
    expect(calls[0].method, 'PUT');
    expect(calls[0].url.toString(), 'https://api.test/me/devices/abc%3Adef');
    expect(jsonDecode(calls[0].body), {'platform': 'android'});
    expect(calls[0].headers['Authorization'], 'Bearer id-token');
    expect(calls[1].method, 'DELETE');
  });
}
