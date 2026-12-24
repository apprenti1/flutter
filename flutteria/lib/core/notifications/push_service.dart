import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../l10n/gen/app_localizations.dart';
import 'device_token_api.dart';
import 'local_notifications.dart';
import 'push_payload.dart';

/// Notifications push (Firebase Cloud Messaging) côté app.
///
/// Les 3 situations d'un push :
/// - app au premier plan : `onMessage` → on affiche nous-mêmes une
///   notification locale (sauf si la conversation est déjà ouverte) ;
/// - app en arrière-plan : Android/iOS affichent la notification ; le toucher
///   déclenche `onMessageOpenedApp` ;
/// - app fermée : idem, et au lancement `getInitialMessage()` donne le push touché.
/// Dans tous les cas, le toucher ouvre la `route` du push avec go_router.
class PushService {
  PushService({
    required this.devices,
    required this.local,
    required this.openRoute,
    required this.openConversationId,
    required this.l10n,
    this.onPushReceived,
    FirebaseMessaging? messaging,
  }) : _messagingOverride = messaging;

  /// API des appareils (PUT/DELETE /me/devices/{token}).
  final DeviceTokenApi devices;

  /// Notifications locales (bannière app ouverte).
  final LocalNotifications local;
  final FirebaseMessaging? _messagingOverride;

  /// Navigation vers une route (go_router).
  final void Function(String route) openRoute;

  /// Conversation affichée à l'écran en ce moment (pas de bannière pour elle).
  final String? Function() openConversationId;

  /// Textes (noms des canaux) dans la langue de l'app.
  final AppLocalizations Function() l10n;

  /// Appelé à chaque push reçu app ouverte (mise à jour du widget).
  final void Function(Map<String, dynamic> data)? onPushReceived;

  FirebaseMessaging get _messaging => _messagingOverride ?? FirebaseMessaging.instance;

  final _subscriptions = <StreamSubscription<Object?>>[];
  StreamSubscription<String>? _tokenRefresh;
  String? _token;
  bool _started = false;

  /// Push disponibles : Android et iOS (le web demanderait une clé VAPID et un service worker).
  static bool get supported => LocalNotifications.supported;

  /// Écoute les push et traite celui qui a lancé l'app. À appeler une fois.
  Future<void> start() async {
    if (!supported || _started) return;
    _started = true;
    await local.init(l10n(), onTap: openRoute);
    _subscriptions
      ..add(FirebaseMessaging.onMessage.listen(_onForegroundMessage))
      ..add(FirebaseMessaging.onMessageOpenedApp.listen((m) => openRoute(routeFromPushData(m.data))));

    // App lancée par le toucher d'un push FCM, ou d'une notification locale.
    final initial = await _messaging.getInitialMessage();
    final route = initial != null ? routeFromPushData(initial.data) : await local.launchRoute();
    if (route != null) openRoute(route);
  }

  /// Demande la permission (Android 13+, iOS) puis enregistre le jeton auprès
  /// de l'API. Retourne `false` si l'utilisateur a refusé.
  Future<bool> register() async {
    if (!supported) return false;
    final settings = await _messaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) return false;
    try {
      // Jeton d'enregistrement FCM (encore le mode par défaut ; le mode
      // « installation ID » de firebase_messaging 17 est optionnel).
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();
      if (token != null) await _send(token);
    } catch (error) {
      // iOS : le jeton APNs peut arriver plus tard ; onTokenRefresh prendra le relais.
      debugPrint('push : jeton indisponible ($error)');
    }
    // ignore: deprecated_member_use
    _tokenRefresh ??= _messaging.onTokenRefresh.listen((token) => unawaited(_send(token)));
    return true;
  }

  Future<void> _send(String token) async {
    _token = token;
    try {
      await devices.register(token);
    } catch (error) {
      debugPrint('push : enregistrement du jeton refusé ($error)');
    }
  }

  /// Ne plus recevoir de push sur ce téléphone.
  ///
  /// [signedIn] : on peut encore appeler l'API (coupure dans les Paramètres,
  /// ou juste avant la déconnexion). Après la déconnexion, on supprime
  /// seulement le jeton : FCM le refusera et le serveur l'effacera tout seul.
  Future<void> unregister({required bool signedIn}) async {
    if (!supported) return;
    await _tokenRefresh?.cancel();
    _tokenRefresh = null;
    final token = _token;
    _token = null;
    if (signedIn && token != null) {
      try {
        await devices.unregister(token);
      } catch (_) {}
    }
    try {
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
    } catch (_) {}
  }

  /// La permission est-elle refusée dans les réglages du téléphone ?
  Future<bool> isBlocked() async {
    if (!supported) return false;
    final settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.denied;
  }

  void _onForegroundMessage(RemoteMessage message) {
    final data = {
      ...message.data,
      if (message.notification?.title != null) 'title': message.notification!.title,
      if (message.notification?.body != null) 'body': message.notification!.body,
    };
    onPushReceived?.call(data);
    if (!shouldShowInForeground(data, openConversationId: openConversationId())) return;
    final texts = l10n();
    final isMessage = isMessagePush(data);
    unawaited(
      local.show(
        id: localNotificationId(data),
        title: '${data['title'] ?? 'SpotShare'}',
        body: '${data['body'] ?? ''}',
        channelId: isMessage ? NotificationChannels.messages : NotificationChannels.social,
        channelName: isMessage ? texts.systemChannelMessagesName : texts.systemChannelSocialName,
        route: routeFromPushData(data),
        tag: data['conversationId'] as String?,
      ),
    );
  }

  void dispose() {
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    unawaited(_tokenRefresh?.cancel());
  }
}
