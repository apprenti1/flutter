// Barre latérale du back-office : logo, 4 groupes de pages avec pastilles,
// « Retour à l'app ». Réduite aux icônes sur tablette (maquette < 1180 px).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/router/routes.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/widgets/spotshare_logo.dart';
import '../../providers/admin_providers.dart';
import '../common/admin_format.dart';

/// Une entrée de la barre latérale.
class AdminNavItem {
  const AdminNavItem(this.path, this.icon, this.selectedIcon);
  final String path;
  final IconData icon;
  final IconData selectedIcon;
}

/// Groupes de la maquette (`NAV`) : Pilotage, Modération, Contenus, Système.
const adminNavGroups = [
  [AdminNavItem(Routes.admin, Icons.grid_view_outlined, Icons.grid_view_rounded)],
  [
    AdminNavItem(Routes.adminSuggestions, Icons.merge_type_outlined, Icons.merge_type),
    AdminNavItem(Routes.adminReports, Icons.outlined_flag, Icons.flag),
  ],
  [
    AdminNavItem(Routes.adminSpots, Icons.place_outlined, Icons.place),
    AdminNavItem(Routes.adminPosts, Icons.photo_library_outlined, Icons.photo_library),
    AdminNavItem(Routes.adminUsers, Icons.people_outline, Icons.people),
  ],
  [
    AdminNavItem(Routes.adminAudit, Icons.history, Icons.history),
    AdminNavItem(Routes.adminSettings, Icons.tune, Icons.tune),
  ],
];

String adminNavLabel(AppLocalizations l10n, String path) => switch (path) {
  Routes.adminSuggestions => l10n.adminNavSuggestions,
  Routes.adminReports => l10n.adminNavReports,
  Routes.adminSpots => l10n.adminNavSpots,
  Routes.adminPosts => l10n.adminNavPosts,
  Routes.adminUsers => l10n.adminNavUsers,
  Routes.adminAudit => l10n.adminNavAudit,
  Routes.adminSettings => l10n.adminNavSettings,
  _ => l10n.adminNavDashboard,
};

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({super.key, required this.location, this.compact = false, this.onNavigate});

  final String location;

  /// Icônes seules (tablette).
  final bool compact;

  /// Appelé avant de changer de page (fermer le tiroir sur téléphone).
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final groups = [l10n.adminGroupOverview, l10n.adminGroupModeration, l10n.adminGroupContent, l10n.adminGroupSystem];
    return Container(
      width: compact ? 72 : 248,
      decoration: BoxDecoration(color: colors.bg, border: Border(right: BorderSide(color: colors.line))),
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Brand(compact: compact),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(
              children: [
                for (var i = 0; i < adminNavGroups.length; i++)
                  _NavGroup(
                    title: groups[i],
                    items: adminNavGroups[i],
                    location: location,
                    compact: compact,
                    onNavigate: onNavigate,
                  ),
              ],
            ),
          ),
          _SidebarTile(
            icon: Icons.arrow_back,
            label: l10n.navBackToApp,
            compact: compact,
            selected: false,
            muted: true,
            onTap: () => context.go(Routes.home),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (compact) {
      return Center(
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(12)),
          child: Text(
            'S',
            style: TextStyle(fontFamily: 'GrandHotel', fontSize: 24, fontWeight: FontWeight.w600, color: colors.onPrimary),
          ),
        ),
      );
    }
    return Row(
      children: [
        const SizedBox(width: 8),
        const SpotShareLogo(size: 30),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: colors.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(99)),
          child: Text(
            context.l10n.adminPill.toUpperCase(),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: context.primaryInk),
          ),
        ),
      ],
    );
  }
}

class _NavGroup extends StatelessWidget {
  const _NavGroup({
    required this.title,
    required this.items,
    required this.location,
    required this.compact,
    this.onNavigate,
  });

  final String title;
  final List<AdminNavItem> items;
  final String location;
  final bool compact;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!compact)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
              child: Text(
                title.toUpperCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: context.colors.muted),
              ),
            ),
          for (final item in items)
            _NavEntry(item: item, selected: item.path == location, compact: compact, onNavigate: onNavigate),
        ],
      ),
    );
  }
}

/// Entrée de navigation avec sa pastille (propositions, signalements).
class _NavEntry extends ConsumerWidget {
  const _NavEntry({required this.item, required this.selected, required this.compact, this.onNavigate});

  final AdminNavItem item;
  final bool selected;
  final bool compact;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badge = switch (item.path) {
      Routes.adminSuggestions => ref.watch(pendingSuggestionsCountProvider),
      Routes.adminReports => ref.watch(openReportGroupsCountProvider),
      _ => 0,
    };
    return _SidebarTile(
      icon: selected ? item.selectedIcon : item.icon,
      label: adminNavLabel(context.l10n, item.path),
      compact: compact,
      selected: selected,
      badge: badge,
      badgeDanger: item.path == Routes.adminReports,
      onTap: () {
        onNavigate?.call();
        context.go(item.path);
      },
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.icon,
    required this.label,
    required this.compact,
    required this.selected,
    required this.onTap,
    this.badge = 0,
    this.badgeDanger = false,
    this.muted = false,
  });

  final IconData icon;
  final String label;
  final bool compact;
  final bool selected;
  final VoidCallback onTap;
  final int badge;
  final bool badgeDanger;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = muted ? colors.muted : colors.fg;
    final pill = badge > 0 ? _Badge(count: badge, danger: badgeDanger) : null;
    return Tooltip(
      message: compact ? label : '',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Material(
          color: selected ? colors.surface2 : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: compact
                  ? Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [Icon(icon, size: 22, color: fg), if (pill != null) Positioned(top: -8, right: 0, child: pill)],
                    )
                  : Row(
                      children: [
                        Icon(icon, size: 22, color: fg),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14, color: fg, fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
                          ),
                        ),
                        ?pill,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.count, required this.danger});
  final int count;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Container(
        key: ValueKey(count),
        constraints: const BoxConstraints(minWidth: 20),
        height: 20,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: danger ? colors.like : colors.primary, borderRadius: BorderRadius.circular(99)),
        child: Text(
          '$count',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: danger ? colors.bg : colors.onPrimary),
        ),
      ),
    );
  }
}
