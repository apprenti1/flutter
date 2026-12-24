import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/adaptive_sheet.dart';
import '../../../../core/notifications/push_providers.dart';
import '../../../../core/offline/offline_providers.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../profile/presentation/widgets/edit_profile_sheet.dart';
import 'settings_common.dart';

/// Compte (mobile) : modifier le profil, mes signets, back-office, déconnexion.
class AccountSection extends ConsumerWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final me = ref.watch(currentUserProvider).value;
    final isModerator = me?.isModerator ?? false;
    final chevron = Icon(Icons.chevron_right, color: colors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(l10n.settingsAccount),
        SettingsGroup(
          children: [
            SettingsRow(
              icon: Icons.account_circle_outlined,
              label: l10n.profileEdit,
              trailing: chevron,
              onTap: () => showEditProfileSheet(context),
            ),
            SettingsRow(
              icon: Icons.bookmark_border,
              label: l10n.settingsMyBookmarks,
              trailing: chevron,
              onTap: () => openMyBookmarks(context, ref),
            ),
            if (isModerator)
              SettingsRow(
                icon: Icons.verified_user_outlined,
                label: l10n.navAdmin,
                trailing: _RoleTrailing(role: me!.role),
                onTap: context.openAdmin,
              ),
            SettingsRow(
              icon: Icons.logout,
              label: l10n.authLogout,
              color: colors.like,
              onTap: () => confirmLogout(context, ref),
            ),
          ],
        ),
        if (isModerator)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l10n.settingsAdminHint, style: TextStyle(fontSize: 12, color: colors.muted)),
          ),
      ],
    );
  }
}

class _RoleTrailing extends StatelessWidget {
  const _RoleTrailing({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.colors.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(role == UserRole.admin ? l10n.coreRoleAdmin : l10n.coreRoleModerator,
            style: TextStyle(fontSize: 12, color: muted)),
        const SizedBox(width: 8),
        Icon(Icons.open_in_new, size: 18, color: muted),
      ],
    );
  }
}

/// « Mes signets » : ouvre mon profil directement sur l'onglet Signets.
void openMyBookmarks(BuildContext context, WidgetRef ref) {
  final uid = ref.read(currentUidProvider);
  if (uid == null) return;
  ref.read(profileTabProvider(uid).notifier).select(ProfileTab.saved);
  context.openUser(uid);
}

/// Confirmation avant la déconnexion (`openLogout` de la maquette) ; le
/// routeur renvoie ensuite vers l'écran de connexion.
Future<void> confirmLogout(BuildContext context, WidgetRef ref) async {
  final confirmed = await showAdaptiveSheet<bool>(context, builder: (_) => const LogoutConfirmation());
  if (confirmed != true) return;
  try {
    await ref.read(pushAwareSignOutProvider)();
  } catch (error) {
    if (context.mounted) showErrorSnackBar(context, error);
  }
}

/// Contenu de la feuille : avatar, « Se déconnecter de elias ? », 2 boutons.
class LogoutConfirmation extends ConsumerWidget {
  const LogoutConfirmation({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final me = ref.watch(currentUserProvider).value;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppAvatar(url: me?.avatarUrl, size: 60, ring: true),
          const SizedBox(height: 12),
          Text(l10n.settingsLogoutTitle(me?.label ?? ''), textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(l10n.settingsLogoutBody, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, color: colors.muted)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              key: const ValueKey('confirm-logout'),
              style: OutlinedButton.styleFrom(foregroundColor: colors.like, side: BorderSide(color: colors.line)),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.authLogout, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.tonal(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
          ),
        ],
      ),
    );
  }
}

/// « Simuler le mode hors ligne » + nombre d'opérations en attente (OFF).
class OfflineSwitchTile extends ConsumerWidget {
  const OfflineSwitchTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final simulated = ref.watch(offlineSimulationProvider);
    final pending = ref.watch(pendingOpsProvider).value?.length ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(simulated ? Icons.cloud_off_outlined : Icons.cloud_done_outlined, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.settingsOffline, style: const TextStyle(fontSize: 15)),
                Text(l10n.settingsOfflineHint, style: TextStyle(fontSize: 12, color: colors.muted)),
                Text(l10n.settingsPendingOps(pending),
                    style: TextStyle(fontSize: 12, color: pending > 0 ? colors.primary : colors.muted)),
              ],
            ),
          ),
          Switch(
            value: simulated,
            onChanged: (value) async {
              final message = value ? l10n.settingsOfflineOn : l10n.settingsOfflineOff;
              await ref.read(offlineSimulationProvider.notifier).set(value);
              if (context.mounted) showInfoSnackBar(context, message);
            },
          ),
        ],
      ),
    );
  }
}

/// « Notifications push » (zone Système) : rien sur le web et le bureau
/// (`pushSupportedProvider`). Sous-titre d'alerte si le téléphone les bloque.
class PushSwitchTile extends ConsumerWidget {
  const PushSwitchTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(pushSupportedProvider)) return const SizedBox.shrink();
    final l10n = context.l10n;
    final colors = context.colors;
    final enabled = ref.watch(pushEnabledProvider);
    final blocked = ref.watch(pushBlockedProvider).value ?? false;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(enabled ? Icons.notifications_active_outlined : Icons.notifications_off_outlined, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.systemPushToggle, style: const TextStyle(fontSize: 15)),
                Text(
                  blocked ? l10n.systemPushBlocked : l10n.systemPushToggleSubtitle,
                  style: TextStyle(fontSize: 12, color: blocked ? colors.like : colors.muted),
                ),
              ],
            ),
          ),
          Switch(value: enabled, onChanged: ref.read(pushEnabledProvider.notifier).set),
        ],
      ),
    );
  }
}
