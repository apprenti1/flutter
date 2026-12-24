import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../l10n/l10n.dart';
import '../router/navigation.dart';
import '../router/routes.dart';
import '../theme/spot_colors.dart';
import '../widgets/app_avatar.dart';
import '../widgets/count_badge.dart';
import '../widgets/spotshare_logo.dart';
import 'nav_items.dart';

/// Barre latérale desktop (NAV-03) : 5 onglets, Notifications, Créer, Profil ;
/// en bas Back-office (modérateurs et admins) et Paramètres.
class DesktopSidebar extends ConsumerWidget {
  const DesktopSidebar({super.key, required this.current, required this.location, required this.onSelect});

  final AppTab current;

  /// Chemin affiché, pour allumer Notifications / Profil / Paramètres.
  final String location;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider).value;
    final uid = ref.watch(currentUidProvider);
    final stacked = location.split('/').where((s) => s.isNotEmpty).toList();
    // Page empilée affichée (notifications, user/<uid>, settings) : elle prime sur l'onglet.
    final page = stacked.length > (current == AppTab.home ? 0 : 1)
        ? stacked[current == AppTab.home ? 0 : 1]
        : null;
    final onMyProfile = uid != null && location.endsWith('/${Routes.userSegment}/$uid');
    final messagesUnread = ref.watch(unreadConversationsCountProvider);
    final notifUnread = ref.watch(unreadNotificationsCountProvider).value ?? 0;

    return Container(
      width: 244,
      decoration: BoxDecoration(border: Border(right: BorderSide(color: context.colors.line, width: 0.5))),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(padding: EdgeInsets.fromLTRB(24, 28, 24, 28), child: SpotShareLogo(size: 30)),
            for (final tab in AppTab.values)
              _SidebarItem(
                icon: tabInfo(context, tab).icon,
                activeIcon: tabInfo(context, tab).activeIcon,
                label: tabInfo(context, tab).label,
                selected: tab == current && page == null,
                badge: tab == AppTab.messages ? messagesUnread : 0,
                onTap: () => onSelect(tab),
              ),
            _SidebarItem(
              icon: Icons.favorite_border,
              activeIcon: Icons.favorite,
              label: l10n.navNotifications,
              selected: page == Routes.notificationsSegment,
              badge: notifUnread,
              onTap: context.openNotifications,
            ),
            _SidebarItem(
              icon: Icons.add_circle_outline,
              activeIcon: Icons.add_circle,
              label: l10n.navCreate,
              selected: false,
              onTap: () => context.openCreate(),
            ),
            _SidebarItem(
              leading: AppAvatar(url: user?.avatarUrl, size: 24),
              label: l10n.navProfile,
              selected: onMyProfile,
              onTap: uid == null ? null : () => context.openUser(uid),
            ),
            const Spacer(),
            if (user?.isModerator ?? false)
              _SidebarItem(
                icon: Icons.shield_outlined,
                activeIcon: Icons.shield,
                label: l10n.navAdmin,
                selected: false,
                onTap: context.openAdmin,
              ),
            _SidebarItem(
              icon: Icons.settings_outlined,
              activeIcon: Icons.settings,
              label: l10n.navSettings,
              selected: page == Routes.settingsSegment,
              onTap: context.openSettings,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    this.icon,
    this.activeIcon,
    this.leading,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final IconData? icon;
  final IconData? activeIcon;
  final Widget? leading;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final iconWidget = leading ?? Icon(selected ? activeIcon : icon, size: 26);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                CountBadge(count: badge, child: iconWidget),
                const SizedBox(width: 16),
                Text(label, style: TextStyle(fontSize: 15, fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
