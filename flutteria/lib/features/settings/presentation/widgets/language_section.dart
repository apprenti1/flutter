import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/preferences.dart';
import '../../../../core/theme/spot_colors.dart';
import 'settings_common.dart';

/// Langue FR / EN, mémorisée sur l'appareil (décision 1, PREF-05).
class LanguageSection extends ConsumerWidget {
  const LanguageSection({super.key, this.desktop = false});

  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Langue affichée : la choisie, sinon celle du téléphone (résolue par l'app).
    final current = context.languageCode;
    final languages = [('fr', l10n.settingsLanguageFr), ('en', l10n.settingsLanguageEn)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (desktop) ...[
          SettingsTitle(title: l10n.settingsLanguage, description: l10n.settingsLanguageDesc),
          const SizedBox(height: 24),
        ] else
          SectionLabel(l10n.settingsLanguage),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SettingsGroup(
            children: [
              for (final (code, name) in languages)
                _LanguageRow(
                  code: code,
                  name: name,
                  selected: code == current,
                  showCode: desktop,
                  onTap: () => ref.read(preferencesProvider.notifier).setLanguage(code),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.code,
    required this.name,
    required this.selected,
    required this.showCode,
    required this.onTap,
  });

  final String code;
  final String name;
  final bool selected;
  final bool showCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                if (showCode) ...[
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: colors.surface2,
                    child: Text(code.toUpperCase(),
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.fg)),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(child: Text(name, style: const TextStyle(fontSize: 15))),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    selected ? Icons.check_circle : Icons.radio_button_unchecked,
                    key: ValueKey(selected),
                    size: 24,
                    color: selected ? colors.primary : colors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
