import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/palettes.dart';
import '../../../../core/theme/preferences.dart';
import '../../../../core/theme/spot_colors.dart';
import 'palette_card.dart';
import 'settings_common.dart';

/// Apparence : mode Système / Clair / Sombre puis les 5 palettes (PREF-01).
class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key, this.desktop = false});

  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (desktop)
          SettingsTitle(title: l10n.settingsAppearance, description: l10n.settingsAppearanceDesc)
        else
          SectionLabel(l10n.settingsAppearance),
        SizedBox(height: desktop ? 28 : 0),
        Text(l10n.settingsMode, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        if (desktop) Text(l10n.settingsModeDesc, style: TextStyle(fontSize: 13, color: colors.muted)),
        const SizedBox(height: 8),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: const ThemeModeSelector()),
        const _ModeHint(),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Text(l10n.settingsTheme, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
            if (!desktop) Text(l10n.settingsThemeHint, style: TextStyle(fontSize: 12, color: colors.muted)),
          ],
        ),
        if (desktop) Text(l10n.settingsThemeDesc, style: TextStyle(fontSize: 13, color: colors.muted)),
        const SizedBox(height: 10),
        PaletteGrid(minCardWidth: desktop ? 240 : 150),
      ],
    );
  }
}

/// Sélecteur segmenté : le fond blanc glisse sous le mode choisi (`seg-indicator`).
class ThemeModeSelector extends ConsumerWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final mode = ref.watch(preferencesProvider.select((p) => p.themeMode));
    final modes = [
      (ThemeMode.system, Icons.smartphone, l10n.settingsModeSystem),
      (ThemeMode.light, Icons.light_mode_outlined, l10n.settingsModeLight),
      (ThemeMode.dark, Icons.dark_mode_outlined, l10n.settingsModeDark),
    ];
    final index = modes.indexWhere((m) => m.$1 == mode);
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: colors.surface2, borderRadius: BorderRadius.circular(12)),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            alignment: Alignment(-1 + index.toDouble(), 0),
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.bg,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: const [BoxShadow(blurRadius: 3, color: Color(0x22000000))],
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (value, icon, label) in modes)
                Expanded(
                  child: _ModeButton(
                    icon: icon,
                    label: label,
                    selected: value == mode,
                    onTap: () => ref.read(preferencesProvider.notifier).setThemeMode(value),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.colors.fg : context.colors.muted;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: color)),
            ),
          ],
        ),
      ),
    );
  }
}

/// « Suit le réglage du téléphone (actuellement : Clair). » en mode Système.
class _ModeHint extends ConsumerWidget {
  const _ModeHint();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mode = ref.watch(preferencesProvider.select((p) => p.themeMode));
    if (mode != ThemeMode.system) return const SizedBox(height: 6);
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        l10n.settingsModeSystemHint(dark ? l10n.settingsModeDark : l10n.settingsModeLight),
        style: TextStyle(fontSize: 12, color: context.colors.muted),
      ),
    );
  }
}

/// Grille des 5 palettes : 2 colonnes sur mobile, autant que possible sur desktop.
class PaletteGrid extends StatelessWidget {
  const PaletteGrid({super.key, required this.minCardWidth});

  final double minCardWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final columns = ((constraints.maxWidth + gap) / (minCardWidth + gap)).floor().clamp(1, 5);
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final palette in AppPalette.values) SizedBox(width: width, child: PaletteCard(palette: palette)),
          ],
        );
      },
    );
  }
}
