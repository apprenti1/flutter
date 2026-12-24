import 'package:material_ui/material_ui.dart';

import '../theme/spot_colors.dart';

/// 5 étoiles : affichage d'une moyenne, ou saisie d'une note si [onChanged].
///
/// Seul ce widget se reconstruit quand la note change (FEED-04).
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.value, this.size = 18, this.onChanged});

  /// Moyenne (demi-étoiles affichées) ou note de l'utilisateur (0 = aucune).
  final double value;
  final double size;

  /// Appelé avec 1 à 5 quand l'utilisateur touche une étoile.
  final ValueChanged<int>? onChanged;

  IconData _icon(int index) {
    if (value >= index) return Icons.star_rounded;
    if (value >= index - 0.5) return Icons.star_half_rounded;
    return Icons.star_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onChanged == null ? null : () => onChanged!(i),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: onChanged == null ? 0 : 3),
              child: Icon(
                _icon(i),
                size: size,
                color: value >= i - 0.5 ? colors.star : colors.muted,
                semanticLabel: onChanged == null ? null : '$i/5',
              ),
            ),
          ),
      ],
    );
  }
}
