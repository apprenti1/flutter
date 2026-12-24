import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../features/admin/presentation/admin_routes.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/create/presentation/create_routes.dart';
import '../../features/feed/presentation/feed_routes.dart';
import '../../features/immersive/presentation/immersive_routes.dart';
import '../../features/map/presentation/map_routes.dart';
import '../../features/messages/presentation/messages_routes.dart';
import '../../features/notifications/presentation/notifications_routes.dart';
import '../../features/post/presentation/post_routes.dart';
import '../../features/profile/presentation/profile_routes.dart';
import '../../features/search/presentation/search_routes.dart';
import '../../features/settings/presentation/settings_routes.dart';
import '../../features/spot/presentation/spot_routes.dart';
import '../layout/app_shell.dart';
import '../widgets/empty_state.dart';
import 'routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Pages empilables sous chaque onglet (Post, Spot, Profil, Paramètres,
/// Notifications). Elles restent dans le shell : la barre de navigation reste
/// visible (BRIEF, règles de navigation).
List<RouteBase> _stackedRoutes() => [
  GoRoute(
    path: '${Routes.postSegment}/:postId',
    builder: (context, state) => PostDetailScreen(postId: state.pathParameters['postId']!),
  ),
  GoRoute(
    path: '${Routes.spotSegment}/:spotId',
    builder: (context, state) => SpotScreen(spotId: state.pathParameters['spotId']!),
  ),
  GoRoute(
    path: '${Routes.userSegment}/:uid',
    builder: (context, state) => ProfileScreen(uid: state.pathParameters['uid']!),
  ),
  GoRoute(path: Routes.settingsSegment, builder: (context, state) => const SettingsScreen()),
  GoRoute(path: Routes.notificationsSegment, builder: (context, state) => const NotificationsScreen()),
];

/// Une branche (onglet) du shell : sa racine et les pages empilables.
StatefulShellBranch _branch(String root, Widget screen, {List<RouteBase> extra = const []}) =>
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: root,
          builder: (context, state) => screen,
          routes: [..._stackedRoutes(), ...extra],
        ),
      ],
    );

/// Routeur de l'app (PLAN §1.4) : 5 onglets dans un `StatefulShellRoute`,
/// création plein écran, back-office séparé, redirections d'authentification.
final routerProvider = Provider<GoRouter>((ref) {
  // Relance les redirections quand la connexion ou le rôle change.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.listen(currentUserProvider.select((u) => u.value?.role), (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final uid = auth.value;
      final user = ref.read(currentUserProvider);
      final path = state.uri.path;
      // Alias de NAV-05 : /home et /profile.
      if (uid != null && path == '/home') return Routes.home;
      if (uid != null && path == '/profile') return Routes.user(uid);
      return redirectFor(
        state.uri,
        authLoading: auth.isLoading && !auth.hasValue,
        loggedIn: uid != null,
        isModerator: user.hasValue ? (user.value?.isModerator ?? false) : null,
      );
    },
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: const EmptyState(icon: Icons.link_off),
    ),
    routes: [
      GoRoute(path: Routes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (context, state) => const RegisterScreen()),
      GoRoute(
        path: Routes.create,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            CreatePostScreen(initialSpotId: state.uri.queryParameters['spotId']),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          _branch(Routes.home, const FeedScreen()),
          _branch(Routes.search, const SearchScreen()),
          _branch(Routes.immersive, const ImmersiveScreen()),
          _branch(Routes.map, const MapScreen()),
          _branch(
            Routes.messages,
            const MessagesScreen(),
            extra: [
              GoRoute(
                path: ':convId',
                builder: (context, state) =>
                    ConversationScreen(conversationId: state.pathParameters['convId']!),
              ),
            ],
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: Routes.admin,
            builder: (context, state) => const AdminDashboardScreen(),
            routes: [
              GoRoute(path: 'suggestions', builder: (context, state) => const AdminSuggestionsScreen()),
              GoRoute(path: 'reports', builder: (context, state) => const AdminReportsScreen()),
              GoRoute(path: 'spots', builder: (context, state) => const AdminSpotsScreen()),
              GoRoute(path: 'posts', builder: (context, state) => const AdminPostsScreen()),
              GoRoute(path: 'users', builder: (context, state) => const AdminUsersScreen()),
              GoRoute(path: 'audit', builder: (context, state) => const AdminAuditScreen()),
              GoRoute(path: 'settings', builder: (context, state) => const AdminSettingsScreen()),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);

  // Deep links (décision 4) : https://hainu.fr/spotshare/spot/<id> → /spot/<id>.
  // Sur le web, l'URL du navigateur est déjà gérée par go_router.
  if (!kIsWeb) {
    final sub = AppLinks().uriLinkStream.listen((uri) {
      final location = deepLinkToLocation(uri);
      if (location != null) router.go(location);
    }, onError: (_) {});
    ref.onDispose(sub.cancel);
  }
  return router;
});
