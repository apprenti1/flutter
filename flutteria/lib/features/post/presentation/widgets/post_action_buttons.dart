import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../../../../domain/usecases/format.dart';
import '../providers/interaction_providers.dart';
import 'guarded_action.dart';

/// Apparence des boutons d'action : carte du fil, colonne de l'Immersif
/// (icône + libellé blancs) ou ronds gris de l'Immersif desktop.
enum ActionStyle { card, reel, round }

/// Bouton ♥ : seul ce widget se reconstruit quand le J'aime change (FEED-04).
class LikeButton extends ConsumerWidget {
  const LikeButton({super.key, required this.postId, this.style = ActionStyle.card});

  final String postId;
  final ActionStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(likeViewProvider(postId));
    final colors = context.colors;
    final icon = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
      child: Icon(
        view.liked ? Icons.favorite : Icons.favorite_border,
        key: ValueKey(view.liked),
        size: style == ActionStyle.reel ? 32 : 27,
        color: view.liked ? colors.like : (style == ActionStyle.reel ? Colors.white : colors.fg),
      ),
    );
    return ActionButtonFrame(
      style: style,
      tooltip: view.liked ? context.l10n.feedUnlike : context.l10n.commonLike,
      icon: icon,
      label: style == ActionStyle.card ? null : formatShort(context, view.count),
      onTap: () => guarded(context, () => ref.read(postActionsProvider).toggleLike(postId)),
    );
  }
}

/// Signet du SPOT du post (FAV-07), allumé sur tous les posts de ce spot.
class BookmarkButton extends ConsumerWidget {
  const BookmarkButton({super.key, required this.spotId, this.style = ActionStyle.card});

  final String spotId;
  final ActionStyle style;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final title = ref.read(spotsByIdProvider)[spotId]?.title ?? '';
    final saved = await guarded(context, () => ref.read(postActionsProvider).toggleFavorite(spotId));
    if (saved == null || !context.mounted) return;
    showInfoSnackBar(context, saved ? l10n.feedSaved(title) : l10n.feedUnsaved(title));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(favoriteViewProvider(spotId));
    final colors = context.colors;
    final l10n = context.l10n;
    return ActionButtonFrame(
      style: style,
      tooltip: saved ? l10n.feedUnsaveSpot : l10n.feedSaveSpot,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
        child: Icon(
          saved ? Icons.bookmark : Icons.bookmark_border,
          key: ValueKey(saved),
          size: style == ActionStyle.reel ? 31 : 27,
          color: style == ActionStyle.reel ? Colors.white : (saved ? colors.primary : colors.fg),
        ),
      ),
      label: switch (style) {
        ActionStyle.card => null,
        ActionStyle.reel => l10n.immersiveBookmark,
        ActionStyle.round => l10n.immersiveSpot,
      },
      onTap: () => _toggle(context, ref),
    );
  }
}

/// Bouton simple (commenter, partager) avec la même apparence que les autres.
class PlainActionButton extends StatelessWidget {
  const PlainActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.style = ActionStyle.card,
    this.label,
    this.mirror = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final ActionStyle style;
  final String? label;

  /// Bulle de commentaire retournée, comme l'icône de la maquette.
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    final color = style == ActionStyle.reel ? Colors.white : context.colors.fg;
    Widget glyph = Icon(icon, size: style == ActionStyle.reel ? 30 : 25, color: color);
    if (mirror) glyph = Transform.flip(flipX: true, child: glyph);
    return ActionButtonFrame(style: style, tooltip: tooltip, icon: glyph, label: label, onTap: onTap);
  }
}

/// Cadre commun : zone tactile ≥ 44 px, libellé sous l'icône en Immersif.
class ActionButtonFrame extends StatelessWidget {
  const ActionButtonFrame({
    super.key,
    required this.style,
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.label,
  });

  final ActionStyle style;
  final String tooltip;
  final Widget icon;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    if (style == ActionStyle.card) {
      return IconButton(tooltip: tooltip, onPressed: onTap, icon: icon, constraints: const BoxConstraints.tightFor(width: 44, height: 44), padding: EdgeInsets.zero);
    }
    final reel = style == ActionStyle.reel;
    final colors = context.colors;
    final button = reel
        ? SizedBox(width: 48, height: 40, child: Center(child: icon))
        : Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: colors.surface2, shape: BoxShape.circle),
            child: Center(child: IconTheme.merge(data: const IconThemeData(size: 22), child: icon)),
          );
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 30,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            button,
            if (label != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  label!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: reel ? Colors.white : colors.fg,
                    shadows: reel ? const [Shadow(blurRadius: 4, color: Colors.black54)] : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Compteur sous les boutons de l'Immersif (`1 520` en FR, `1,520` en EN).
String formatShort(BuildContext context, int n) => formatCount(n, context.languageCode);
