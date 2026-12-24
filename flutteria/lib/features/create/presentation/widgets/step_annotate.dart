import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../providers/create_providers.dart';
import 'annotation_canvas.dart';
import 'media_preview.dart';
import 'media_strip.dart';

/// Étape 2 : dessin sur chaque photo (palette, épaisseur, annuler, effacer).
/// Une vidéo n'est que prévisualisée.
///
/// Colonne non défilante : un glisser du doigt dessine au lieu de faire défiler.
class StepAnnotate extends ConsumerWidget {
  const StepAnnotate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = ref.watch(createPostProvider.select((s) => s.activeMedia));
    final count = ref.watch(createPostProvider.select((s) => s.media.length));
    if (media == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Hint(
            icon: media.isVideo ? Icons.videocam_outlined : Icons.brush_outlined,
            text: media.isVideo ? l10n.createVideoNoAnnot : l10n.createAnnotateHint,
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: context.colors.surface2,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: media.aspectRatio,
                    child: media.isVideo
                        ? DraftMediaView(media: media)
                        : AnnotationCanvas(key: ValueKey(media.id), media: media),
                  ),
                ),
              ),
            ),
          ),
          if (!media.isVideo) const _BrushBar(),
          if (!media.isVideo) const _SizeRow(),
          if (count > 1) ...[
            Text(l10n.createWhichMedia, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const MediaStrip(removable: false),
          ],
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.muted;
    return Row(
      children: [
        Icon(icon, size: 16, color: muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 13, color: muted)),
        ),
      ],
    );
  }
}

/// Pastilles de couleur + annuler le dernier trait + tout effacer.
class _BrushBar extends ConsumerWidget {
  const _BrushBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(createPostProvider.select((s) => s.brush.colorIndex));
    final hasStrokes = ref.watch(createPostProvider.select((s) => s.activeMedia?.strokes.isNotEmpty ?? false));
    final notifier = ref.read(createPostProvider.notifier);
    final colors = brushColors(context);
    final l10n = context.l10n;
    final names = [
      l10n.createColorRed,
      l10n.createColorYellow,
      l10n.createColorTheme,
      l10n.createColorInk,
      l10n.createColorWhite,
    ];
    return Row(
      children: [
        for (var i = 0; i < colors.length; i++)
          _ColorDot(color: colors[i], label: names[i], selected: i == selected, onTap: () => notifier.setBrushColor(i)),
        const Spacer(),
        IconButton(
          tooltip: l10n.createUndo,
          onPressed: hasStrokes ? notifier.undoStroke : null,
          icon: const Icon(Icons.undo),
        ),
        IconButton(
          tooltip: l10n.createClear,
          onPressed: hasStrokes ? notifier.clearStrokes : null,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.color, required this.label, required this.selected, required this.onTap});

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: label,
      selected: selected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        radius: 22,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: selected ? 32 : 28,
              height: selected ? 32 : 28,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: selected ? colors.fg : colors.line, width: selected ? 3 : 2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Curseur d'épaisseur (2 à 28 px) avec aperçu du pinceau.
class _SizeRow extends ConsumerWidget {
  const _SizeRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brush = ref.watch(createPostProvider.select((s) => s.brush));
    final color = brushColors(context)[brush.colorIndex];
    return Row(
      children: [
        Text(context.l10n.createBrushSize, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        Expanded(
          child: Slider(
            value: brush.size,
            min: 2,
            max: 28,
            onChanged: ref.read(createPostProvider.notifier).setBrushSize,
          ),
        ),
        SizedBox.square(
          dimension: 44,
          child: Center(
            child: Container(
              width: brush.size,
              height: brush.size,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
      ],
    );
  }
}
