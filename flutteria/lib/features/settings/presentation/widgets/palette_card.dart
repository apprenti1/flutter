import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/palettes.dart';
import '../../../../core/theme/preferences.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/network_media.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';

/// Description d'une palette (`THEMES[...].hint` de core.js).
String paletteHint(AppLocalizations l10n, AppPalette palette) => switch (palette) {
  AppPalette.sunset => l10n.settingsPaletteSunset,
  AppPalette.vinyl => l10n.settingsPaletteVinyl,
  AppPalette.ghost => l10n.settingsPaletteGhost,
  AppPalette.ocean => l10n.settingsPaletteOcean,
  AppPalette.grape => l10n.settingsPaletteGrape,
};

/// Carte d'une palette : aperçu d'un post dans ses couleurs, pastilles,
/// nom et description. Toucher la carte applique la palette tout de suite.
class PaletteCard extends ConsumerWidget {
  const PaletteCard({super.key, required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(preferencesProvider.select((p) => p.palette == palette));
    final colors = context.colors;
    final l10n = context.l10n;
    return Semantics(
      selected: selected,
      button: true,
      label: palette.label,
      child: GestureDetector(
        onTap: () => ref.read(preferencesProvider.notifier).setPalette(palette),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(width: 2, color: selected ? colors.primary : colors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // L'aperçu utilise le mode affiché (clair ou sombre) avec CETTE palette.
              PalettePreview(colors: SpotColors.of(palette, Theme.of(context).brightness)),
              const SizedBox(height: 8),
              _SwatchRow(palette: palette, selected: selected),
              const SizedBox(height: 4),
              Text(palette.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              Text(paletteHint(l10n, palette), maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: colors.muted, height: 1.3)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Les 3 pastilles de couleur + la coche animée de la palette choisie.
class _SwatchRow extends StatelessWidget {
  const _SwatchRow({required this.palette, required this.selected});

  final AppPalette palette;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: 26,
      child: Row(
        children: [
          for (final c in palette.swatch)
            Container(
              width: 14,
              height: 14,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: colors.line)),
            ),
          const Spacer(),
          AnimatedScale(
            scale: selected ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutBack,
            child: CircleAvatar(
              radius: 12,
              backgroundColor: colors.primary,
              child: Icon(Icons.check, size: 15, color: colors.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mini post dans les couleurs de la palette (`themePreviewHTML`) : en-tête
/// avec anneau et bouton S'abonner, photo, actions, J'aime et hashtags.
/// Il montre le post le plus récent du fil, pour un aperçu réaliste.
class PalettePreview extends ConsumerWidget {
  const PalettePreview({super.key, required this.colors});

  final SpotColors colors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final post = ref.watch(postsFeedProvider.select((p) => p.value?.firstOrNull));
    final l10n = context.l10n;
    final small = TextStyle(fontSize: 9, color: colors.fg);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PreviewHeader(colors: colors, post: post, followLabel: l10n.commonFollow),
          SizedBox(
            height: 56,
            width: double.infinity,
            child: ColoredBox(color: colors.surface2, child: NetworkMedia(url: post?.thumbnailUrl)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
            child: Row(
              children: [
                Icon(Icons.favorite, size: 14, color: colors.like),
                const SizedBox(width: 6),
                Icon(Icons.chat_bubble_outline, size: 14, color: colors.fg),
                const SizedBox(width: 6),
                Icon(Icons.send_outlined, size: 14, color: colors.fg),
                const Spacer(),
                Icon(Icons.bookmark, size: 14, color: colors.primary),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 2, 6, 6),
            child: Text.rich(
              TextSpan(style: small, children: [
                TextSpan(text: '${post?.likeCount ?? 842}', style: const TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: ' · ${post?.hashtags.take(2).join(' ') ?? '#sunset'}', style: TextStyle(color: colors.primary)),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewHeader extends StatelessWidget {
  const _PreviewHeader({required this.colors, required this.post, required this.followLabel});

  final SpotColors colors;
  final Post? post;
  final String followLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [
          // Anneau dégradé de la palette autour de l'avatar.
          Container(
            padding: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: colors.ringGradient),
            child: ClipOval(
              child: SizedBox.square(dimension: 20, child: NetworkMedia(url: post?.authorAvatarUrl, fallbackIcon: Icons.person)),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(post?.authorName ?? 'SpotShare', maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: colors.fg)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(4)),
            child: Text(followLabel, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: colors.onPrimary)),
          ),
        ],
      ),
    );
  }
}
