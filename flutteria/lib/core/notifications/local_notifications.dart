import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../l10n/gen/app_localizations.dart';

/// Canaux Android (Android 8+). Les ids doivent être ceux de `server/push.py`.
/// L'utilisateur peut régler chaque canal dans les paramètres du téléphone.
class NotificationChannels {
  const NotificationChannels._();

  static const social = 'social';
  static const messages = 'messages';
  static const sync = 'sync';

  /// Icône monochrome de la barre d'état (android/app/src/main/res/drawable).
  static const smallIcon = 'ic_stat_spotshare';
}

/// Les notifications locales : affichées par l'app elle-même (push reçu app
/// ouverte, post publié en arrière-plan). Les push reçus app fermée sont
/// affichés par Android/iOS sans passer par ici.
class LocalNotifications {
  LocalNotifications([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  /// Seules ces plateformes ont des notifications système ici.
  static bool get supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Initialise le plugin et crée les 3 canaux (dans la langue [l10n]).
  /// [onTap] reçoit la route enregistrée dans la notification touchée.
  Future<void> init(AppLocalizations l10n, {void Function(String route)? onTap}) async {
    if (!supported || _ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(NotificationChannels.smallIcon),
        // La permission iOS est demandée par firebase_messaging (PushService).
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final route = response.payload;
        if (route != null && route.isNotEmpty) onTap?.call(route);
      },
    );
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    for (final channel in channels(l10n)) {
      await android?.createNotificationChannel(channel);
    }
    _ready = true;
  }

  /// Les canaux : messages en priorité maximale (son + bannière), le reste haut, la synchro discrète.
  static List<AndroidNotificationChannel> channels(AppLocalizations l10n) => [
    AndroidNotificationChannel(
      NotificationChannels.social,
      l10n.systemChannelSocialName,
      description: l10n.systemChannelSocialDescription,
      importance: Importance.high,
    ),
    AndroidNotificationChannel(
      NotificationChannels.messages,
      l10n.systemChannelMessagesName,
      description: l10n.systemChannelMessagesDescription,
      importance: Importance.max,
    ),
    AndroidNotificationChannel(
      NotificationChannels.sync,
      l10n.systemChannelSyncName,
      description: l10n.systemChannelSyncDescription,
      importance: Importance.defaultImportance,
    ),
  ];

  /// Route de la notification locale qui a lancé l'app (app fermée), sinon `null`.
  Future<String?> launchRoute() async {
    if (!supported) return null;
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  /// Affiche une notification. [route] est ouverte au toucher ; [tag] remplace
  /// une notification précédente de même tag (une par conversation).
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String channelId,
    required String channelName,
    required String route,
    String? tag,
  }) async {
    if (!supported) return;
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      payload: route,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          icon: NotificationChannels.smallIcon,
          color: const Color(0xFFDD2A7B),
          importance: channelId == NotificationChannels.sync ? Importance.defaultImportance : Importance.high,
          priority: channelId == NotificationChannels.sync ? Priority.defaultPriority : Priority.high,
          tag: tag,
          styleInformation: BigTextStyleInformation(body),
          category: channelId == NotificationChannels.messages
              ? AndroidNotificationCategory.message
              : AndroidNotificationCategory.social,
        ),
        iOS: DarwinNotificationDetails(threadIdentifier: tag),
      ),
    );
  }
}
