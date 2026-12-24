import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../router/routes.dart';
import '../startup/app_startup.dart';
import '../router/tab_events.dart';
import '../widgets/offline_banner.dart';
import 'breakpoints.dart';
import 'desktop_sidebar.dart';
import 'mobile_bottom_nav.dart';
import 'mobile_top_bar.dart';

/// Cadre de l'app autour des 5 onglets (PLAN §1.5).
///
/// - Mobile (< 900 px) : barre du haut sur les racines d'onglet (sauf Immersif),
///   barre du bas toujours visible.
/// - Desktop : barre latérale à gauche.
///
/// Règles NAV : changer d'onglet le rouvre à sa racine et prévient l'onglet
/// quitté (vidéos en pause) ; toucher l'onglet actif le ramène à sa racine et
/// demande de remonter en haut ([tabEventProvider]).
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _select(WidgetRef ref, AppTab tab) {
    final current = AppTab.values[navigationShell.currentIndex];
    final events = ref.read(tabEventProvider.notifier);
    events.emit(current, tab == current ? TabEventKind.reselected : TabEventKind.left);
    ref.read(currentTabProvider.notifier).set(tab);
    navigationShell.goBranch(tab.index, initialLocation: true);
  }

  /// L'onglet a pu changer sans la barre (lien `context.go`, conversation
  /// ouverte depuis un profil, toucher d'une notification…) : on prévient
  /// quand même l'onglet quitté (vidéos en pause), après la frame car on ne
  /// modifie pas un provider pendant un build.
  void _syncTabChangedByLink(WidgetRef ref, AppTab tab) {
    final previous = ref.read(currentTabProvider);
    if (previous == tab) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(currentTabProvider) == tab) return;
      ref.read(tabEventProvider.notifier).emit(previous, TabEventKind.left);
      ref.read(currentTabProvider.notifier).set(tab);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // File d'envoi + handler `create_post` actifs dès qu'on est connecté.
    ref.watch(appStartupProvider);
    final tab = AppTab.values[navigationShell.currentIndex];
    _syncTabChangedByLink(ref, tab);
    final location = GoRouterState.of(context).uri.path;
    final body = Column(children: [const OfflineBanner(), Expanded(child: navigationShell)]);

    if (context.isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            DesktopSidebar(current: tab, location: location, onSelect: (t) => _select(ref, t)),
            Expanded(child: body),
          ],
        ),
      );
    }
    // Barre du haut : seulement sur la racine des onglets, hors Immersif.
    final showTopBar = location == tab.root && tab != AppTab.immersive;
    return Scaffold(
      appBar: showTopBar ? const MobileTopBar() : null,
      body: body,
      bottomNavigationBar: MobileBottomNav(current: tab, onSelect: (t) => _select(ref, t)),
    );
  }
}
