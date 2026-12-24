import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';
import '../l10n/l10n.dart';
import '../theme/spot_colors.dart';

/// Icône d'une catégorie (équivalents Material des icônes de la maquette).
IconData categoryIcon(Category category) => switch (category) {
  Category.cafe => Icons.local_cafe_outlined,
  Category.viewpoint => Icons.landscape_outlined,
  Category.streetArt => Icons.palette_outlined,
  Category.restaurant => Icons.restaurant_outlined,
  Category.park => Icons.park_outlined,
  Category.other => Icons.auto_awesome_outlined,
};

/// Libellé traduit d'une catégorie.
String categoryLabel(AppLocalizations l10n, Category category) => switch (category) {
  Category.cafe => l10n.categoryCafe,
  Category.viewpoint => l10n.categoryViewpoint,
  Category.streetArt => l10n.categoryStreetArt,
  Category.restaurant => l10n.categoryRestaurant,
  Category.park => l10n.categoryPark,
  Category.other => l10n.categoryOther,
};

/// Puce de catégorie (filtres, formulaires). [category] `null` = « Tout ».
class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.category, this.selected = false, this.onTap});

  final Category? category;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final c = category;
    return Material(
      color: selected ? colors.fg : colors.surface2,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(c == null ? Icons.apps : categoryIcon(c), size: 16, color: selected ? colors.bg : colors.fg),
              const SizedBox(width: 6),
              Text(
                c == null ? context.l10n.commonAll : categoryLabel(context.l10n, c),
                style: TextStyle(fontWeight: FontWeight.w600, color: selected ? colors.bg : colors.fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
