import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/notifications/push_providers.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/spotshare_logo.dart';
import '../../../../data/providers.dart';
import '../providers/settings_providers.dart';
import '../widgets/account_section.dart';
import '../widgets/appearance_section.dart';
import '../widgets/desktop_sections.dart';
import '../widgets/language_section.dart';
import '../widgets/settings_common.dart';
import '../widgets/suggestions_section.dart';

/// Paramètres (`.../settings`) : une longue page sur mobile, un menu de
/// sections à gauche sur desktop (`renderSettings` de desktop.html).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text(context.l10n.navSettings)),
      body: SafeArea(
        top: false,
        child: context.isDesktop ? const _DesktopSettings() : const _MobileSettings(),
      ),
    );
  }
}

class _MobileSettings extends StatelessWidget {
  const _MobileSettings();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
      children: [
        const AppearanceSection(),
        const SizedBox(height: 28),
        const LanguageSection(),
        const SizedBox(height: 28),
        const AccountSection(),
        const SizedBox(height: 28),
        SectionLabel(l10n.settingsOfflineSection),
        const SettingsGroup(children: [OfflineSwitchTile()]),
        const _PushSection(),
        const SizedBox(height: 28),
        const SuggestionsSection(),
        const SizedBox(height: 32),
        const _Footer(),
      ],
    );
  }
}

/// Section « Notifications » (mobile seulement : pas de push sur le web).
class _PushSection extends ConsumerWidget {
  const _PushSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(pushSupportedProvider)) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 28),
        SectionLabel(context.l10n.navNotifications),
        const SettingsGroup(children: [PushSwitchTile()]),
      ],
    );
  }
}

/// « SpotShare · Version 1.0 » en bas de la page.
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SpotShareLogo(size: 22),
        Text(context.l10n.settingsVersion, style: TextStyle(fontSize: 12, color: context.colors.muted)),
      ],
    );
  }
}

class _DesktopSettings extends ConsumerWidget {
  const _DesktopSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isModerator = ref.watch(currentUserProvider.select((u) => u.value?.isModerator ?? false));
    var section = ref.watch(settingsSectionProvider);
    if (section == SettingsSection.backOffice && !isModerator) section = SettingsSection.account;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 280, child: _SectionMenu(current: section, showBackOffice: isModerator)),
        VerticalDivider(width: 1, color: context.colors.line),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(40, 28, 40, 40),
            // Fondu à chaque changement de section.
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: KeyedSubtree(
                key: ValueKey(section),
                child: switch (section) {
                  SettingsSection.appearance => const AppearanceSection(desktop: true),
                  SettingsSection.language => const LanguageSection(desktop: true),
                  SettingsSection.account => const DesktopAccountSection(),
                  SettingsSection.suggestions => const SuggestionsSection(desktop: true),
                  SettingsSection.backOffice => const BackOfficeSection(),
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Menu de gauche : Apparence, Langue, Compte, Mes propositions, Back-office.
class _SectionMenu extends ConsumerWidget {
  const _SectionMenu({required this.current, required this.showBackOffice});

  final SettingsSection current;
  final bool showBackOffice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final items = [
      (SettingsSection.appearance, Icons.palette_outlined, l10n.settingsAppearance),
      (SettingsSection.language, Icons.translate, l10n.settingsLanguage),
      (SettingsSection.account, Icons.account_circle_outlined, l10n.settingsAccount),
      (SettingsSection.suggestions, Icons.merge_type, l10n.settingsSuggestions),
      if (showBackOffice) (SettingsSection.backOffice, Icons.verified_user_outlined, l10n.navAdmin),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final (section, icon, label) in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: ListTile(
              selected: section == current,
              selectedTileColor: colors.surface2,
              selectedColor: colors.fg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              leading: Icon(icon),
              title: Text(label, style: TextStyle(fontWeight: section == current ? FontWeight.w600 : FontWeight.w400)),
              onTap: () => ref.read(settingsSectionProvider.notifier).select(section),
            ),
          ),
      ],
    );
  }
}
