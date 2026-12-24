import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/spot_colors.dart';
import '../create_actions.dart';
import '../providers/create_providers.dart';

/// Couleurs du pinceau : rouge, jaune, couleur du thème, noir, blanc.
List<Color> brushColors(BuildContext context) {
  final c = context.colors;
  return [c.like, c.star, c.primary, Colors.black, Colors.white];
}

/// Photo + dessin au doigt. Le `RepaintBoundary` permet d'exporter
/// l'ensemble en PNG (voir `exportAnnotation`).
class AnnotationCanvas extends ConsumerWidget {
  const AnnotationCanvas({super.key, required this.media});

  final DraftMedia media;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Seuls les traits de la photo active font reconstruire le dessin.
    final strokes = ref.watch(createPostProvider.select((s) => s.activeMedia?.strokes ?? const <Stroke>[]));
    final notifier = ref.read(createPostProvider.notifier);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        Offset rel(Offset p) => Offset((p.dx / size.width).clamp(0.0, 1.0), (p.dy / size.height).clamp(0.0, 1.0));
        return GestureDetector(
          onPanStart: (d) {
            final colors = brushColors(context);
            final index = ref.read(createPostProvider).brush.colorIndex;
            notifier.startStroke(rel(d.localPosition), colors[index].toARGB32());
          },
          onPanUpdate: (d) => notifier.extendStroke(rel(d.localPosition)),
          child: RepaintBoundary(
            key: ref.watch(annotationBoundaryKeyProvider),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(media.bytes!, fit: BoxFit.fill, gaplessPlayback: true),
                CustomPaint(painter: StrokesPainter(strokes)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Dessine les traits (courbes lissées, bouts arrondis), comme la maquette.
class StrokesPainter extends CustomPainter {
  const StrokesPainter(this.strokes);

  final List<Stroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = Color(stroke.color)
        ..strokeWidth = stroke.width * size.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final pts = [for (final p in stroke.points) Offset(p.dx * size.width, p.dy * size.height)];
      if (pts.length == 1) {
        canvas.drawCircle(pts.first, paint.strokeWidth / 2, paint..style = PaintingStyle.fill);
        continue;
      }
      // Courbe passant par le milieu de chaque segment : trait plus doux.
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length - 1; i++) {
        final mid = (pts[i] + pts[i + 1]) / 2;
        path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
      }
      path.lineTo(pts.last.dx, pts.last.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(StrokesPainter old) => old.strokes != strokes;
}
