import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../home_widget/home_widget_service.dart';
import 'push_service.dart';

/// Push reçu app en arrière-plan ou fermée (Android, iOS).
///
/// Il tourne dans un isolat Dart à part, sans les providers ni l'interface :
/// la notification elle-même est déjà affichée par le système (message
/// « notification + data » du serveur). On se contente de mettre à jour le
/// widget d'écran d'accueil. `@pragma('vm:entry-point')` empêche le
/// compilateur de supprimer cette fonction, appelée seulement par le natif.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await const HomeWidgetService().recordPush({
    ...message.data,
    if (message.notification?.title != null) 'title': message.notification!.title,
    if (message.notification?.body != null) 'body': message.notification!.body,
  });
}

/// À appeler dans `main()` avant `runApp` (exigence de firebase_messaging).
void registerBackgroundPushHandler() {
  if (kIsWeb || !PushService.supported) return;
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
}
