import '../router/routes.dart';

/// Ce qu'affiche le widget Android d'écran d'accueil.
///
/// Les valeurs sont rangées dans les SharedPreferences natives par le paquet
/// `home_widget`, puis lues par le code Kotlin `SpotShareWidgetProvider.kt`
/// (mêmes clés que [HomeWidgetKeys]).
class HomeWidgetData {
  const HomeWidgetData({
    this.unreadMessages = 0,
    this.unreadNotifications = 0,
    this.lastText,
    this.countedConversations = const {},
  });

  /// Conversations non lues (pastille Messages).
  final int unreadMessages;

  /// Notifications non lues (pastille ♥).
  final int unreadNotifications;

  /// Texte de la dernière notification ou du dernier message reçu.
  final String? lastText;

  /// Conversations déjà comptées depuis l'arrière-plan (pour ne pas compter
  /// deux fois la même conversation quand plusieurs messages arrivent).
  final Set<String> countedConversations;

  /// Valeurs exactes calculées par l'app ouverte (providers des pastilles).
  /// Tout est lu → on efface le dernier texte.
  HomeWidgetData withExactCounts({required int messages, required int notifications}) => HomeWidgetData(
    unreadMessages: messages,
    unreadNotifications: notifications,
    lastText: messages == 0 && notifications == 0 ? null : lastText,
  );

  /// Un push vient d'arriver (app ouverte ou en arrière-plan) : on met à jour
  /// le dernier texte et on compte approximativement ; l'app recalculera les
  /// valeurs exactes à sa prochaine ouverture.
  HomeWidgetData withPush(Map<String, dynamic> data) {
    final title = data['title'] as String?;
    final body = data['body'] as String?;
    if (data['type'] == 'message') {
      final conversationId = data['conversationId'] as String? ?? '';
      final isNew = !countedConversations.contains(conversationId);
      return HomeWidgetData(
        unreadMessages: unreadMessages + (isNew ? 1 : 0),
        unreadNotifications: unreadNotifications,
        lastText: _join(title, body),
        countedConversations: {...countedConversations, conversationId},
      );
    }
    return HomeWidgetData(
      unreadMessages: unreadMessages,
      unreadNotifications: unreadNotifications + 1,
      lastText: body ?? title ?? lastText,
      countedConversations: countedConversations,
    );
  }

  static String? _join(String? title, String? body) {
    if (title == null || title.isEmpty) return body;
    if (body == null || body.isEmpty) return title;
    return '$title : $body';
  }

  /// Valeurs à enregistrer pour le Kotlin (chaînes et entiers uniquement).
  Map<String, Object> toStorage() => {
    HomeWidgetKeys.unreadMessages: unreadMessages,
    HomeWidgetKeys.unreadNotifications: unreadNotifications,
    HomeWidgetKeys.lastText: lastText ?? '',
    HomeWidgetKeys.countedConversations: countedConversations.join(','),
  };

  /// Relit les valeurs enregistrées (types souples : int ou long côté Android).
  factory HomeWidgetData.fromStorage(Object? Function(String key) read) {
    int asInt(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
    final text = read(HomeWidgetKeys.lastText) as String?;
    final counted = (read(HomeWidgetKeys.countedConversations) as String?) ?? '';
    return HomeWidgetData(
      unreadMessages: asInt(read(HomeWidgetKeys.unreadMessages)),
      unreadNotifications: asInt(read(HomeWidgetKeys.unreadNotifications)),
      lastText: (text == null || text.isEmpty) ? null : text,
      countedConversations: counted.split(',').where((s) => s.isNotEmpty).toSet(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HomeWidgetData &&
      other.unreadMessages == unreadMessages &&
      other.unreadNotifications == unreadNotifications &&
      other.lastText == lastText &&
      other.countedConversations.length == countedConversations.length &&
      other.countedConversations.containsAll(countedConversations);

  @override
  int get hashCode => Object.hash(unreadMessages, unreadNotifications, lastText, countedConversations.length);
}

/// Clés partagées avec `SpotShareWidgetProvider.kt`.
class HomeWidgetKeys {
  const HomeWidgetKeys._();

  static const unreadMessages = 'unreadMessages';
  static const unreadNotifications = 'unreadNotifications';
  static const lastText = 'lastText';
  static const countedConversations = 'countedConversations';
}

/// Lien envoyé par un bouton du widget → page de l'app.
///
/// `spotshare://widget/create` → `/create`, `.../messages` → `/messages`,
/// `.../notifications` → `/notifications`, le reste → l'accueil.
String widgetUriToRoute(Uri uri) {
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  final action = segments.isEmpty ? '' : segments.first;
  return switch (action) {
    'create' => Routes.create,
    'messages' => Routes.messages,
    'notifications' => Routes.notifications,
    _ => Routes.home,
  };
}
