/// Chemins de l'app (PLAN §1.4). Toujours passer par ces constantes ou par
/// les raccourcis de `navigation.dart`, jamais par des chaînes en dur.
class Routes {
  const Routes._();

  static const login = '/login';
  static const register = '/register';

  // Racines des 5 onglets (branches du StatefulShellRoute).
  static const home = '/';
  static const search = '/search';
  static const immersive = '/immersive';
  static const map = '/map';
  static const messages = '/messages';

  /// Création d'un post, plein écran (hors barre de navigation).
  static const create = '/create';
  static String createAt(String spotId) => '/create?spotId=$spotId';

  static String conversation(String conversationId) => '/messages/$conversationId';

  // Pages « empilées » : elles existent sous chaque onglet, avec le préfixe de
  // l'onglet courant (`/post/p1`, `/search/post/p1`, `/map/spot/s1`…), pour que
  // la barre du bas reste sur le bon onglet. Voir `navigation.dart`.
  static const postSegment = 'post';
  static const spotSegment = 'spot';
  static const userSegment = 'user';
  static const settingsSegment = 'settings';
  static const notificationsSegment = 'notifications';

  static const notifications = '/notifications';
  static const settings = '/settings';
  static String post(String postId) => '/post/$postId';
  static String spot(String spotId) => '/spot/$spotId';
  static String user(String uid) => '/user/$uid';

  // Back-office (shell séparé, modérateurs et admins).
  static const admin = '/admin';
  static const adminSuggestions = '/admin/suggestions';
  static const adminReports = '/admin/reports';
  static const adminSpots = '/admin/spots';
  static const adminPosts = '/admin/posts';
  static const adminUsers = '/admin/users';
  static const adminAudit = '/admin/audit';
  static const adminSettings = '/admin/settings';
}

/// Les 5 onglets, dans l'ordre de la barre du bas (NAV-02).
enum AppTab {
  home(Routes.home, ''),
  search(Routes.search, '/search'),
  immersive(Routes.immersive, '/immersive'),
  map(Routes.map, '/map'),
  messages(Routes.messages, '/messages');

  const AppTab(this.root, this.prefix);

  /// Chemin de la racine de l'onglet.
  final String root;

  /// Préfixe des pages empilées sur cet onglet.
  final String prefix;

  /// Onglet auquel appartient un chemin (`/search/post/p1` → search).
  static AppTab ofLocation(String path) {
    for (final tab in [search, immersive, map, messages]) {
      if (path == tab.root || path.startsWith('${tab.root}/')) return tab;
    }
    return home;
  }
}

/// Convertit un lien partagé en chemin de l'app (décision 4) :
/// `https://hainu.fr/spotshare/spot/s1` → `/spot/s1` ; `/spotshare/post/p1` → `/post/p1`.
/// Retourne `null` si le lien n'est pas un lien SpotShare reconnu.
String? deepLinkToLocation(Uri uri) {
  var segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.isNotEmpty && segments.first == 'spotshare') segments = segments.sublist(1);
  if (segments.length == 2 && segments[1].isNotEmpty) {
    if (segments[0] == 'spot') return Routes.spot(segments[1]);
    if (segments[0] == 'post') return Routes.post(segments[1]);
  }
  return null;
}

/// Règles de redirection, en fonction pure pour être testée (AUTH-18 à AUTH-21, BO-01).
///
/// - [authLoading] : l'état de connexion n'est pas encore connu → on ne bouge pas.
/// - Déconnecté : toute page → `/login?from=<page>` (sauf login et register).
/// - Connecté sur login/register → `from` s'il existe (SHARE-03), sinon l'accueil.
/// - `/admin/**` : réservé aux modérateurs et admins ([isModerator] `null` = profil
///   en cours de chargement → on attend).
String? redirectFor(
  Uri uri, {
  required bool authLoading,
  required bool loggedIn,
  required bool? isModerator,
}) {
  final path = uri.path;
  final onAuthPage = path == Routes.login || path == Routes.register;
  if (authLoading) return null;
  if (!loggedIn) {
    if (onAuthPage) return null;
    final from = uri.toString();
    return from == Routes.home ? Routes.login : '${Routes.login}?from=${Uri.encodeComponent(from)}';
  }
  if (onAuthPage) {
    final from = uri.queryParameters['from'];
    return (from != null && from.startsWith('/') && !from.startsWith(Routes.login)) ? from : Routes.home;
  }
  if (path == Routes.admin || path.startsWith('${Routes.admin}/')) {
    if (isModerator == false) return Routes.home;
  }
  // Ancien chemin du profil (NAV-05) et liens web `/spotshare/...`.
  if (path.startsWith('/spotshare/')) return deepLinkToLocation(uri) ?? Routes.home;
  return null;
}
