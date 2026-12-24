import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/category_chip.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/feed_providers.dart';

/// Rangée façon « stories » (maquette `renderStories`) : « Publier » sur
/// mobile, puis « Tout » et les 6 catégories en filtres rapides.
class CategoryStoriesRow extends ConsumerWidget {
  const CategoryStoriesRow({super.key, this.desktop = false});

  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(feedCategoryProvider);
    final notifier = ref.read(feedCategoryProvider.notifier);
    return SizedBox(
      height: desktop ? 96 : 108,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: desktop ? 0 : 12, vertical: 8),
        children: [
          if (!desktop) const _PublishStory(),
          for (final c in <Category?>[null, ...Category.values])
            _CategoryStory(
              category: c,
              active: selected == c,
              dimmed: selected != null && selected != c,
              size: desktop ? 58 : 66,
              onTap: () => notifier.toggle(c),
            ),
        ],
      ),
    );
  }
}

/// Mon avatar avec un « + » : ouvre la création d'un post.
class _PublishStory extends ConsumerWidget {
  const _PublishStory();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider).value;
    final colors = context.colors;
    return _StoryFrame(
      label: context.l10n.feedYourPost,
      muted: true,
      onTap: () => context.openCreate(),
      circle: Stack(
        children: [
          Padding(padding: const EdgeInsets.all(3), child: AppAvatar(url: me?.avatarUrl, size: 60)),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle, border: Border.all(color: colors.bg, width: 3)),
              child: Icon(Icons.add, size: 14, color: colors.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryStory extends StatelessWidget {
  const _CategoryStory({required this.category, required this.active, required this.dimmed, required this.size, required this.onTap});

  final Category? category;
  final bool active;

  /// Un autre filtre est actif : anneau gris (« story déjà vue »).
  final bool dimmed;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final c = category;
    final label = c == null ? l10n.commonAll : categoryLabel(l10n, c);
    return Semantics(
      selected: active,
      button: true,
      label: l10n.feedFilterLabel(label),
      child: _StoryFrame(
        label: label,
        bold: active,
        onTap: onTap,
        circle: Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: dimmed ? null : colors.ringGradient, color: dimmed ? colors.line : null),
          child: Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(shape: BoxShape.circle, color: colors.bg),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(shape: BoxShape.circle, color: active ? colors.primary : colors.surface),
              child: Icon(c == null ? Icons.apps : categoryIcon(c), size: size * 0.4, color: active ? colors.onPrimary : colors.fg),
            ),
          ),
        ),
      ),
    );
  }
}

class _StoryFrame extends StatelessWidget {
  const _StoryFrame({required this.label, required this.circle, required this.onTap, this.bold = false, this.muted = false});

  final String label;
  final Widget circle;
  final VoidCallback onTap;
  final bool bold;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            circle,
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontWeight: bold ? FontWeight.w600 : null, color: muted ? context.colors.muted : null),
            ),
          ],
        ),
      ),
    );
  }
}
