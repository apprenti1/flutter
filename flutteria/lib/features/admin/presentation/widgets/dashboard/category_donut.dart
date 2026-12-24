// Donut « Spots par catégorie » : anneau dessiné avec un CustomPainter, une
// teinte de la couleur principale par catégorie, survol = catégorie au centre.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/widgets/category_chip.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';

/// Opacité de chaque part, de la plus grande à la plus petite (maquette).
const _opacities = [1.0, 0.75, 0.55, 0.4, 0.28, 0.18];
double _opacity(int i) => i < _opacities.length ? _opacities[i] : 0.15;

class CategoryDonut extends ConsumerStatefulWidget {
  const CategoryDonut({super.key});

  @override
  ConsumerState<CategoryDonut> createState() => _CategoryDonutState();
}

class _CategoryDonutState extends ConsumerState<CategoryDonut> {
  /// Catégorie survolée (état local d'affichage).
  Category? _hot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final spots = ref.watch(allSpotsProvider).value ?? const <Spot>[];
    final counts = spotsPerCategory(spots);
    final total = spots.length;
    final hotCount = counts.where((c) => c.$1 == _hot).map((c) => c.$2).firstOrNull;
    return Wrap(
      spacing: 24,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox.square(
          dimension: 160,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size.square(160),
                painter: DonutPainter(
                  values: [for (final c in counts) c.$2],
                  hot: _hot == null ? null : counts.indexWhere((c) => c.$1 == _hot),
                  color: colors.primary,
                  track: colors.surface2,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${hotCount ?? total}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  Text(
                    _hot == null ? l10n.adminDonutTotal : categoryLabel(l10n, _hot!),
                    style: TextStyle(fontSize: 12, color: colors.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 160, maxWidth: 260),
          child: Column(
            children: [
              for (var i = 0; i < counts.length; i++)
                _LegendRow(
                  category: counts[i].$1,
                  count: counts[i].$2,
                  total: total,
                  opacity: _opacity(i),
                  hot: _hot == counts[i].$1,
                  onHover: (on) => setState(() => _hot = on ? counts[i].$1 : null),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.category,
    required this.count,
    required this.total,
    required this.opacity,
    required this.hot,
    required this.onHover,
  });

  final Category category;
  final int count;
  final int total;
  final double opacity;
  final bool hot;
  final ValueChanged<bool> onHover;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTapDown: (_) => onHover(true),
        onTapUp: (_) => onHover(false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: hot ? colors.surface2 : null, borderRadius: BorderRadius.circular(8)),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: colors.primary.withValues(alpha: opacity), shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Icon(categoryIcon(category), size: 16, color: colors.muted),
              const SizedBox(width: 6),
              Expanded(child: Text(categoryLabel(context.l10n, category), style: const TextStyle(fontSize: 14))),
              Text('$count', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              SizedBox(
                width: 44,
                child: Text(
                  '${total == 0 ? 0 : (count * 100 / total).round()} %',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 12, color: colors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DonutPainter extends CustomPainter {
  DonutPainter({required this.values, required this.hot, required this.color, required this.track});

  final List<int> values;

  /// Part survolée : les autres pâlissent.
  final int? hot;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 20.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2 + 4);
    canvas.drawCircle(rect.center, arcRect.width / 2, Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke);
    final total = values.fold(0, (a, b) => a + b);
    if (total == 0) return;
    final gap = values.length > 1 ? 0.03 : 0.0;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * math.pi;
      final dim = hot != null && hot != i;
      final paint = Paint()
        ..color = color.withValues(alpha: _opacity(i) * (dim ? 0.35 : 1))
        ..style = PaintingStyle.stroke
        ..strokeWidth = hot == i ? stroke + 4 : stroke;
      canvas.drawArc(arcRect, start, math.max(0, sweep - gap), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(DonutPainter old) =>
      old.hot != hot || old.color != color || old.track != track || old.values.join(',') != values.join(',');
}
