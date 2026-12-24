import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../providers/spot_providers.dart';

/// Bascule le signet et affiche un toast (FAV-03, FAV-07).
Future<void> toggleSpotBookmark(BuildContext context, WidgetRef ref, String spotId) async {
  final l10n = context.l10n;
  try {
    final saved = await ref.read(toggleFavoriteProvider)(spotId);
    if (context.mounted) showInfoSnackBar(context, saved ? l10n.spotSavedToast : l10n.spotUnsavedToast);
  } catch (e) {
    if (context.mounted) showErrorSnackBar(context, e);
  }
}

/// Icône signet seule (aperçu de la carte). Seul ce bouton se reconstruit
/// quand le signet change (FAV-05).
class SpotBookmarkButton extends ConsumerWidget {
  const SpotBookmarkButton({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(isFavoriteProvider(spotId)).value ?? false;
    return IconButton(
      tooltip: context.l10n.commonBookmark,
      onPressed: () => toggleSpotBookmark(context, ref, spotId),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
        child: Icon(
          saved ? Icons.bookmark : Icons.bookmark_border,
          key: ValueKey(saved),
          color: saved ? context.colors.fg : null,
        ),
      ),
    );
  }
}

/// Bouton « Signet » / « Enregistré » de la page Spot, plein si actif.
class SpotBookmarkPill extends ConsumerWidget {
  const SpotBookmarkPill({super.key, required this.spotId, this.dense = false});

  final String spotId;

  /// Desktop : bouton compact (barre d'actions).
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final saved = ref.watch(isFavoriteProvider(spotId)).value ?? false;
    return SpotActionButton(
      key: const ValueKey('spot-bookmark'),
      dense: dense,
      icon: saved ? Icons.bookmark : Icons.bookmark_border,
      label: saved ? l10n.spotSaved : l10n.commonBookmark,
      background: saved ? (dense ? colors.fg : colors.primary) : colors.surface2,
      foreground: saved ? (dense ? colors.bg : colors.onPrimary) : colors.fg,
      onPressed: () => toggleSpotBookmark(context, ref, spotId),
    );
  }
}

/// Bouton d'action de la page Spot (fond plein ou contour), avec une
/// transition douce quand ses couleurs changent.
class SpotActionButton extends StatelessWidget {
  const SpotActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.background,
    this.foreground,
    this.outlined = false,
    this.dense = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color? background;
  final Color? foreground;
  final bool outlined;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = foreground ?? colors.fg;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: dense ? 36 : 44,
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : (background ?? colors.surface2),
        borderRadius: BorderRadius.circular(dense ? 8 : 12),
        border: outlined ? Border.all(color: colors.line) : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(dense ? 8 : 12),
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: dense ? 14 : 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: dense ? 16 : 18, color: fg),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: dense ? 13 : 14)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
