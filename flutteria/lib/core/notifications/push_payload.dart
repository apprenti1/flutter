import '../router/routes.dart';

/// Lecture des données (`data`) d'une notification push envoyée par l'API
/// (`server/push.py`). Fonctions pures : testées sans Firebase.
///
/// Exemple de données reçues :
/// `{type: "message", route: "/messages/dm_lea_me", conversationId: "dm_lea_me",
///   title: "Léa", body: "Salut !"}`

/// Chemins que l'app accepte d'ouvrir depuis une notification. On ne fait pas
/// confiance aveuglément à la donnée reçue : une route inconnue ouvre la page
/// Notifications.
final _allowedRoutes = <RegExp>[
  RegExp(r'^/post/[\w-]+$'),
  RegExp(r'^/spot/[\w-]+$'),
  RegExp(r'^/user/[\w-]+$'),
  RegExp(r'^/messages/[\w-]+$'),
  RegExp(r'^/notifications$'),
  RegExp(r'^/create$'),
  RegExp(r'^/admin(/[a-z]+)?$'),
];

/// Route go_router à ouvrir quand on touche la notification.
String routeFromPushData(Map<String, dynamic> data) {
  final route = data['route'];
  if (route is String && _allowedRoutes.any((r) => r.hasMatch(route))) return route;
  // Ancienne forme ou donnée incomplète : on se rabat sur les ids connus.
  final conversationId = data['conversationId'];
  if (conversationId is String && conversationId.isNotEmpty) return Routes.conversation(conversationId);
  final postId = data['postId'];
  if (postId is String && postId.isNotEmpty) return Routes.post(postId);
  final spotId = data['spotId'];
  if (spotId is String && spotId.isNotEmpty) return Routes.spot(spotId);
  return Routes.notifications;
}

/// Id de la conversation affichée par ce chemin (`/messages/c1` → `c1`), sinon `null`.
String? conversationIdOfPath(String path) {
  final match = RegExp(r'^/messages/([\w-]+)$').firstMatch(path);
  return match?.group(1);
}

/// Faut-il afficher une notification locale pour un push reçu app ouverte ?
///
/// Non si l'utilisateur lit déjà cette conversation (le message apparaît à
/// l'écran, une bannière serait du bruit). Oui dans tous les autres cas.
bool shouldShowInForeground(Map<String, dynamic> data, {required String? openConversationId}) {
  if (data['type'] != 'message') return true;
  final conversationId = data['conversationId'] ?? conversationIdOfPath('${data['route']}');
  return openConversationId == null || conversationId != openConversationId;
}

/// Est-ce un push de messagerie (canal Messages) ?
bool isMessagePush(Map<String, dynamic> data) => data['type'] == 'message';

/// Id stable de la notification locale : une par conversation (le nouveau
/// message remplace l'ancien), sinon une par push.
int localNotificationId(Map<String, dynamic> data) {
  final conversationId = data['conversationId'];
  if (conversationId is String) return conversationId.hashCode & 0x7fffffff;
  return '${data['type']}${data['route']}${data['body']}'.hashCode & 0x7fffffff;
}
