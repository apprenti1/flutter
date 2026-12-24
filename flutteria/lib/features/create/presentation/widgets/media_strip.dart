import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../create_actions.dart';
import '../providers/create_providers.dart';
import 'media_preview.dart';

/// Bande horizontale des médias choisis.
///
/// - Étape 1 ([removable]) : glisser-déposer pour changer l'ordre (appui
///   long puis glisser), croix pour retirer, toucher pour sélectionner.
/// - Étape 2 : toucher pour choisir la photo à annoter.
class MediaStrip extends ConsumerWidget {
  const MediaStrip({super.key, required this.removable});

  final bool removable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = ref.watch(createPostProvider.select((s) => s.media));
    final active = ref.watch(createPostProvider.select((s) => s.activeIndex));
    final notifier = ref.read(createPostProvider.notifier);
    return SizedBox(
      height: 96,
      child: ReorderableListView.builder(
        scrollDirection: Axis.horizontal,
        buildDefaultDragHandles: false,
        itemCount: media.length,
        onReorderItem: removable ? notifier.reorder : (_, _) {},
        itemBuilder: (context, i) {
          final tile = _StripTile(
            media: media[i],
            index: i,
            selected: i == active,
            removable: removable,
            onTap: () => removable ? notifier.selectMedia(i) : selectMediaToAnnotate(ref, i),
            onRemove: () => notifier.removeMedia(i),
          );
          return removable
              ? ReorderableDelayedDragStartListener(key: ValueKey(media[i].id), index: i, child: tile)
              : KeyedSubtree(key: ValueKey(media[i].id), child: tile);
        },
      ),
    );
  }
}

class _StripTile extends StatelessWidget {
  const _StripTile({
    required this.media,
    required this.index,
    required this.selected,
    required this.removable,
    required this.onTap,
    required this.onRemove,
  });

  final DraftMedia media;
  final int index;
  final bool selected;
  final bool removable;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // La croix déborde sur la marge (8 px en haut, 10 à droite) : elle reste
    // dans la Stack pour rester cliquable.
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, right: 10),
          child: Semantics(
            button: true,
            label: context.l10n.createMediaN(index + 1),
            selected: selected,
            child: GestureDetector(
              onTap: onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: selected ? colors.primary : Colors.transparent, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: MediaThumb(media: media),
                ),
              ),
            ),
          ),
        ),
        if (removable) Positioned(top: 0, right: 0, child: _RemoveButton(onPressed: onRemove)),
      ],
    );
  }
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: context.l10n.createRemoveMedia,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: colors.fg,
            shape: BoxShape.circle,
            border: Border.all(color: colors.bg, width: 2),
          ),
          child: Icon(Icons.close, size: 15, color: colors.bg),
        ),
      ),
    );
  }
}
