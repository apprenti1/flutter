import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/notifications/push_providers.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../data/providers.dart';
import '../../../../domain/usecases/format.dart';
import '../../../profile/presentation/widgets/edit_profile_sheet.dart';
import '../providers/settings_providers.dart';
import 'account_section.dart';
import 'settings_common.dart';

/// Carte bordée des réglages desktop.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: context.colors.line),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: const EdgeInsets.all(14), child: child)),
      ),
    );
  }
}

/// Compte (desktop, `accountHTML`) : connecté en tant que, hors ligne, déconnexion.
class DesktopAccountSection extends ConsumerWidget {
  const DesktopAccountSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final me = ref.watch(currentUserProvider).value;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 620),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsTitle(title: l10n.settingsAccount, description: l10n.settingsAccountDesc),
          const SizedBox(height: 24),
          _Card(
            child: Row(
              children: [
                AppAvatar(url: me?.avatarUrl, size: 48),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.settingsSignedInAs, style: TextStyle(fontSize: 12, color: colors.muted)),
                      Text(me?.label ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                FilledButton.tonal(onPressed: () => showEditProfileSheet(context), child: Text(l10n.profileEdit)),
              ],
            ),
          ),
          _Card(
            onTap: () => openMyBookmarks(context, ref),
            child: Row(
              children: [
                const Icon(Icons.bookmark_border),
                const SizedBox(width: 14),
                Expanded(child: Text(l10n.settingsMyBookmarks, style: const TextStyle(fontWeight: FontWeight.w600))),
                Icon(Icons.chevron_right, color: colors.muted),
              ],
            ),
          ),
          const _Card(child: OfflineSwitchTile()),
          if (ref.watch(pushSupportedProvider)) const _Card(child: PushSwitchTile()),
          _Card(
            onTap: () => confirmLogout(context, ref),
            child: Row(
              children: [
                Icon(Icons.logout, color: colors.like),
                const SizedBox(width: 14),
                Text(l10n.authLogout, style: TextStyle(color: colors.like, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Back-office (desktop, modérateurs et admins) : indicateurs + lien.
class BackOfficeSection extends ConsumerWidget {
  const BackOfficeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = context.languageCode;
    final stats = ref.watch(settingsAdminStatsProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsTitle(title: l10n.navAdmin, description: l10n.settingsBoDesc),
        const SizedBox(height: 24),
        // Les indicateurs apparaissent quand `GET /admin/stats` a répondu.
        if (stats != null)
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Kpi(icon: Icons.merge_type, value: formatCount(stats.pendingSuggestions, lang), label: l10n.settingsBoPending),
              _Kpi(icon: Icons.flag, value: formatCount(stats.openReports, lang), label: l10n.settingsBoReports),
              _Kpi(icon: Icons.photo_library, value: formatCount(stats.posts, lang), label: l10n.settingsBoPosts),
            ],
          ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: context.openAdmin,
          icon: const Icon(Icons.verified_user),
          label: Text(l10n.settingsBoOpen),
        ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(border: Border.all(color: colors.line), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: colors.primary),
            const SizedBox(width: 8),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 13, color: colors.muted)),
        ],
      ),
    );
  }
}
