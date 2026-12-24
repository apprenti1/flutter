import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../l10n/l10n.dart';
import '../router/navigation.dart';
import '../theme/spot_colors.dart';
import '../widgets/app_avatar.dart';
import '../widgets/count_badge.dart';
import '../widgets/spotshare_logo.dart';

/// Barre du haut mobile (NAV-01) : logo ; +, ♥ avec pastille, avatar → profil.
class MobileTopBar extends StatelessWidget implements PreferredSizeWidget {
  const MobileTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(54);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: context.colors.bg,
        border: Border(bottom: BorderSide(color: context.colors.line, width: 0.5)),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 54,
          child: Row(
            children: [
              const SizedBox(width: 16),
              const SpotShareLogo(size: 30),
              const Spacer(),
              IconButton(
                tooltip: l10n.navCreate,
                icon: const Icon(Icons.add_circle_outline, size: 27),
                onPressed: () => context.openCreate(),
              ),
              const _NotificationsButton(),
              const _ProfileButton(),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationsButton extends ConsumerWidget {
  const _NotificationsButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadNotificationsCountProvider).value ?? 0;
    return IconButton(
      tooltip: context.l10n.navNotifications,
      icon: CountBadge(count: unread, child: const Icon(Icons.favorite_border, size: 27)),
      onPressed: context.openNotifications,
    );
  }
}

class _ProfileButton extends ConsumerWidget {
  const _ProfileButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final uid = ref.watch(currentUidProvider);
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Semantics(
        button: true,
        label: context.l10n.navProfile,
        child: AppAvatar(
          url: user?.avatarUrl,
          size: 26,
          ring: true,
          onTap: uid == null ? null : () => context.openUser(uid),
        ),
      ),
    );
  }
}
