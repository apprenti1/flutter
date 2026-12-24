import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/spot_colors.dart';
import '../widgets/shell/admin_global_search.dart';
import '../widgets/shell/admin_popover.dart';
import '../widgets/shell/admin_sidebar.dart';
import '../widgets/shell/admin_top_controls.dart';

/// Cadre du back-office (maquette admin.html) : barre latérale à gauche,
/// barre du haut, page courante [child]. Responsive (BO-12) :
/// - ≥ 1180 px : barre latérale complète ;
/// - 720 à 1180 px (tablette) : barre réduite aux icônes ;
/// - < 720 px (téléphone) : menu dans un tiroir.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouter.of(context).state.uri.path;
    return CallbackShortcuts(
      bindings: {
        // Ctrl K : focus sur la recherche globale (comme la maquette).
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () =>
            ref.read(adminSearchFocusProvider).requestFocus(),
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final phone = width < 720;
            return Scaffold(
              backgroundColor: context.colors.surface,
              drawer: phone
                  ? Drawer(child: AdminSidebar(location: location, onNavigate: () => Navigator.of(context).pop()))
                  : null,
              body: SafeArea(
                child: Row(
                  children: [
                    if (!phone) AdminSidebar(location: location, compact: width < 1180),
                    Expanded(
                      child: Column(
                        children: [
                          AdminTopBar(width: width, showMenu: phone),
                          // Changement de page en fondu.
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: KeyedSubtree(key: ValueKey(location), child: child),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Barre du haut : recherche globale, palette, mode, langue, notifications
/// envoyées, retour à l'app, compte. Les contrôles se replient sur petit écran.
class AdminTopBar extends StatelessWidget {
  const AdminTopBar({super.key, required this.width, required this.showMenu});

  final double width;
  final bool showMenu;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: showMenu ? 8 : 24),
      decoration: BoxDecoration(color: colors.bg, border: Border(bottom: BorderSide(color: colors.line))),
      child: Row(
        children: [
          if (showMenu)
            Builder(
              builder: (context) => IconButton(
                tooltip: context.l10n.adminMenu,
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          const Expanded(child: Align(alignment: Alignment.centerLeft, child: SizedBox(width: 448, child: AdminGlobalSearch()))),
          const SizedBox(width: 12),
          if (width >= 900) ...[ThemePopover(showLabel: width >= 1280), const SizedBox(width: 8)],
          if (width >= 1100) ...[const ModeToggle(), const SizedBox(width: 8), const LanguageToggle(), const SizedBox(width: 8)],
          const SentPopover(),
          const SizedBox(width: 8),
          if (width >= 720) ...[
            TopBarBox(
              tooltip: context.l10n.navBackToApp,
              onTap: () => context.go(Routes.home),
              child: const Icon(Icons.arrow_back, size: 18),
            ),
            const SizedBox(width: 8),
          ],
          AccountPopover(showName: width >= 1024),
        ],
      ),
    );
  }
}
