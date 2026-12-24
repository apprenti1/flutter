import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../home_widget/home_widget_providers.dart';
import '../router/app_router.dart';
import '../theme/preferences.dart';
import 'device_token_api.dart';
import 'local_notifications.dart';
import 'push_payload.dart';
import 'push_service.dart';
import 'system_l10n.dart';

final localNotificationsProvider = Provider<LocalNotifications>((ref) => LocalNotifications());

final deviceTokenApiProvider = Provider<DeviceTokenApi>((ref) => DeviceTokenApi(ref.watch(apiClientProvider)));

/// Chemin affiché en ce moment (`/messages/dm_lea_me`…), suivi par
/// [systemIntegrationProvider] à chaque navigation.
class CurrentPathNotifier extends Notifier<String> {
  @override
  String build() => '/';

  void set(String path) {
    if (state != path) state = path;
  }
}

final currentPathProvider = NotifierProvider<CurrentPathNotifier, String>(CurrentPathNotifier.new);

/// Conversation ouverte à l'écran (aucune bannière push pour elle).
final openConversationIdProvider = Provider<String?>(
  (ref) => conversationIdOfPath(ref.watch(currentPathProvider)),
);

/// Réglage « Notifications push » de ce téléphone (activé par défaut).
/// Le changer enregistre ou retire le jeton auprès de l'API.
class PushEnabledNotifier extends Notifier<bool> {
  static const prefsKey = 'pushEnabled';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(prefsKey) ?? true;

  Future<void> set(bool enabled) async {
    state = enabled;
    await ref.read(sharedPreferencesProvider).setBool(prefsKey, enabled);
  }
}

final pushEnabledProvider = NotifierProvider<PushEnabledNotifier, bool>(PushEnabledNotifier.new);

/// Les push existent-ils sur cette plateforme ? (non sur le web et le bureau)
final pushSupportedProvider = Provider<bool>((ref) => PushService.supported);

/// Notifications refusées dans les réglages du téléphone ?
final pushBlockedProvider = FutureProvider<bool>((ref) => ref.watch(pushServiceProvider).isBlocked());

/// Ouvre la page d'un push : `go` (et non `push`) pour que l'app arrive
/// directement sur le bon onglet, même au démarrage à froid.
void openPushRoute(GoRouter router, String route) => scheduleMicrotask(() => router.go(route));

final pushServiceProvider = Provider<PushService>((ref) {
  final router = ref.watch(routerProvider);
  final service = PushService(
    devices: ref.watch(deviceTokenApiProvider),
    local: ref.watch(localNotificationsProvider),
    openRoute: (route) => openPushRoute(router, route),
    openConversationId: () => ref.read(openConversationIdProvider),
    l10n: () => systemL10n(ref.read(preferencesProvider).languageCode),
    onPushReceived: (data) => unawaited(ref.read(homeWidgetServiceProvider).recordPush(data)),
  );
  ref.onDispose(service.dispose);
  return service;
});

/// Déconnexion « propre » : retire d'abord ce téléphone des destinataires
/// (l'API demande encore le jeton de connexion), vide le widget, puis se
/// déconnecte. À utiliser à la place de `signOutProvider` dans les Paramètres.
final pushAwareSignOutProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    await ref.read(pushServiceProvider).unregister(signedIn: true);
    await ref.read(homeWidgetServiceProvider).clear();
    await ref.read(signOutProvider)();
  },
);
