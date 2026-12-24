// Contrôles de la barre du haut : palette, mode clair/sombre, langue,
// notifications envoyées et compte (maquette `renderTopbar`).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/notifications/push_providers.dart';
import '../../../../../core/router/routes.dart';
import '../../../../../core/theme/palettes.dart';
import '../../../../../core/theme/preferences.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/utils/time_ago.dart';
import '../../../../../core/widgets/app_avatar.dart';
import '../../../../../data/providers.dart';
import '../../providers/admin_actions.dart';
import '../../providers/admin_providers.dart';
import '../common/admin_format.dart';
import '../common/admin_ui.dart';
import 'admin_popover.dart';

/// Rond en dégradé des 3 couleurs d'une palette.
class PaletteDot extends StatelessWidget {
  const PaletteDot(this.palette, {super.key, this.size = 20});
  final AppPalette palette;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: palette.swatch),
    ),
  );
}

/// Bouton « Sunset ▾ » et liste des 5 palettes (maquette `pop-theme`).
class ThemePopover extends ConsumerWidget {
  const ThemePopover({super.key, this.showLabel = true});
  final bool showLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(preferencesProvider.select((p) => p.palette));
    return AdminPopover(
      anchor: (toggle) => TopBarBox(
        tooltip: context.l10n.adminPrefsTheme,
        onTap: toggle,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PaletteDot(palette),
            if (showLabel) ...[
              const SizedBox(width: 8),
              Text(palette.label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
            ],
            Icon(Icons.expand_more, size: 16, color: context.colors.muted),
          ],
        ),
      ),
      content: (close) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PopoverTitle(context.l10n.adminPrefsTheme),
          for (final p in AppPalette.values)
            ListTile(
              dense: true,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              leading: PaletteDot(p, size: 24),
              title: Text(p.label, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: p == palette ? Icon(Icons.check_circle, color: context.primaryInk) : null,
              onTap: () {
                ref.read(preferencesProvider.notifier).setPalette(p);
                close();
              },
            ),
        ],
      ),
    );
  }
}

/// Système / Clair / Sombre (icônes, comme la maquette).
class ModeToggle extends ConsumerWidget {
  const ModeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mode = ref.watch(preferencesProvider.select((p) => p.themeMode));
    final items = [
      (ThemeMode.system, Icons.desktop_windows_outlined, l10n.adminModeSystem),
      (ThemeMode.light, Icons.light_mode_outlined, l10n.adminModeLight),
      (ThemeMode.dark, Icons.dark_mode_outlined, l10n.adminModeDark),
    ];
    return _ToggleGroup(
      children: [
        for (final (m, icon, label) in items)
          _ToggleButton(
            selected: mode == m,
            tooltip: label,
            onTap: () => ref.read(preferencesProvider.notifier).setThemeMode(m),
            child: Icon(icon, size: 18),
          ),
      ],
    );
  }
}

/// FR / EN.
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = context.languageCode;
    return _ToggleGroup(
      children: [
        for (final code in ['fr', 'en'])
          _ToggleButton(
            selected: current == code,
            tooltip: context.l10n.adminPrefsLang,
            onTap: () => ref.read(preferencesProvider.notifier).setLanguage(code),
            child: Text(code.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
      ],
    );
  }
}

class _ToggleGroup extends StatelessWidget {
  const _ToggleGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    height: 36,
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: context.colors.line),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  );
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({required this.selected, required this.tooltip, required this.onTap, required this.child});
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected ? colors.bg : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        elevation: selected ? 1 : 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: IconTheme.merge(
            data: IconThemeData(color: selected ? colors.fg : colors.muted),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: selected ? colors.fg : colors.muted),
              child: SizedBox(width: 32, height: 30, child: Center(child: child)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Notifications envoyées par l'API pendant la session (avion en papier).
class SentPopover extends ConsumerWidget {
  const SentPopover({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sent = ref.watch(sentNotificationsProvider);
    return AdminPopover(
      width: 320,
      anchor: (toggle) => Badge(
        isLabelVisible: sent.isNotEmpty,
        label: Text('${sent.length}'),
        backgroundColor: context.colors.primary,
        textColor: context.colors.onPrimary,
        child: TopBarBox(tooltip: l10n.adminSentTitle, onTap: toggle, child: const Icon(Icons.send_outlined, size: 18)),
      ),
      content: (close) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.adminSentTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(l10n.adminSentHint, style: TextStyle(fontSize: 12, color: context.colors.muted)),
              ],
            ),
          ),
          if (sent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
              child: Text(l10n.adminSentEmpty, textAlign: TextAlign.center, style: TextStyle(color: context.colors.muted)),
            ),
          for (final n in sent.take(20)) _SentTile(n),
        ],
      ),
    );
  }
}

class _SentTile extends ConsumerWidget {
  const _SentTile(this.n);
  final SentNotification n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = userOrUnknown(context, ref.watch(adminUsersByIdProvider), n.recipientId);
    final spot = ref.watch(spotsByIdProvider)[n.spotId]?.title ?? n.spotId ?? '';
    final text = switch (n.type) {
      'edit_approved' => l10n.adminNotifEditApproved(spot),
      'edit_rejected' => l10n.adminNotifEditRejected(spot),
      _ => l10n.adminNotifReportResolved,
    };
    return ListTile(
      dense: true,
      leading: AppAvatar(url: user.avatarUrl, size: 32),
      title: Text('${l10n.adminSentTo(user.handle)} · ${timeAgo(l10n, n.at)}', style: TextStyle(fontSize: 12, color: context.colors.muted)),
      subtitle: Text(text, style: TextStyle(fontSize: 14, color: context.colors.fg)),
    );
  }
}

/// Avatar, nom et rôle ; menu : compte, préférences, retour à l'app, déconnexion.
class AccountPopover extends ConsumerWidget {
  const AccountPopover({super.key, this.showName = true});
  final bool showName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider).value;
    if (me == null) return const SizedBox.shrink();
    return AdminPopover(
      anchor: (toggle) => InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: toggle,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppAvatar(url: me.avatarUrl, size: 34),
              if (showName) ...[
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(me.displayName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    RoleBadge(me.role),
                  ],
                ),
              ],
              Icon(Icons.expand_more, size: 16, color: context.colors.muted),
            ],
          ),
        ),
      ),
      content: (close) => _AccountMenu(close: close),
    );
  }
}

class _AccountMenu extends ConsumerWidget {
  const _AccountMenu({required this.close});
  final VoidCallback close;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final me = ref.watch(currentUserProvider).value!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PopoverTitle(l10n.adminAccountTitle),
        ListTile(
          leading: AppAvatar(url: me.avatarUrl, size: 36),
          title: Text(me.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('@${me.handle} · ${roleLabel(l10n, me.role)}'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            me.isAdmin ? l10n.adminAccountHintAdmin : l10n.adminAccountHintMod,
            style: TextStyle(fontSize: 12, color: context.colors.muted),
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(8),
          child: Wrap(spacing: 8, runSpacing: 8, children: [ModeToggle(), LanguageToggle()]),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.arrow_back),
          title: Text(l10n.navBackToApp),
          onTap: () {
            close();
            context.go(Routes.home);
          },
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: Text(l10n.authLogout),
          onTap: () {
            close();
            ref.read(pushAwareSignOutProvider)();
          },
        ),
      ],
    );
  }
}
