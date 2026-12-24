import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'routes.dart';

/// Raccourcis de navigation utilisables par toutes les zones.
///
/// Les pages Post, Spot, Profil, Paramètres et Notifications s'empilent sur
/// l'onglet courant : `context.openPost('p1')` depuis Rechercher pousse
/// `/search/post/p1` (la barre du bas reste sur Rechercher).
extension AppNavigation on BuildContext {
  /// Onglet courant, d'après le chemin affiché.
  AppTab get currentTab => AppTab.ofLocation(GoRouter.of(this).state.uri.path);

  String get _prefix => currentTab.prefix;

  void openPost(String postId) => push('$_prefix/${Routes.postSegment}/$postId');
  void openSpot(String spotId) => push('$_prefix/${Routes.spotSegment}/$spotId');
  void openUser(String uid) => push('$_prefix/${Routes.userSegment}/$uid');
  void openSettings() => push('$_prefix/${Routes.settingsSegment}');
  void openNotifications() => push('$_prefix/${Routes.notificationsSegment}');

  /// Remplace la page Spot courante (redirection d'un spot fusionné, SPOT-27).
  void replaceSpot(String spotId) => pushReplacement('$_prefix/${Routes.spotSegment}/$spotId');

  /// Création d'un post (plein écran), éventuellement sur un spot (POST-18).
  void openCreate({String? spotId}) =>
      push(spotId == null ? Routes.create : Routes.createAt(spotId));

  /// Ouvre une conversation dans l'onglet Messages.
  void openConversation(String conversationId) => go(Routes.conversation(conversationId));

  void openAdmin() => go(Routes.admin);
}
