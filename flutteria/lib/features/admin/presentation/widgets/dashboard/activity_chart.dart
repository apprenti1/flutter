// Graphique d'activité des 14 derniers jours (BO-03), dessiné à la main avec
// un CustomPainter : grille, aire dégradée des posts, ligne pointillée des
// nouveaux utilisateurs, repère et bulle au survol (ou au toucher).
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../domain/admin_rules.dart';
import '../common/admin_format.dart';

/// Données du graphique : un jour, ses posts et ses nouveaux utilisateurs.
class ChartSeries {
  const ChartSeries({required this.days, required this.posts, required this.users});
  final List<DateTime> days;
  final List<int> posts;
  final List<int> users;
}

/// Zone du graphique avec survol : l'index survolé est un état local de dessin.
class ActivityChart extends StatefulWidget {
  const ActivityChart({super.key, required this.series, required this.showPosts, required this.showUsers});

  final ChartSeries series;
  final bool showPosts;
  final bool showUsers;

  @override
  State<ActivityChart> createState() => _ActivityChartState();
}

class _ActivityChartState extends State<ActivityChart> {
  int? _hover;

  void _pick(Offset local, double width) {
    final n = widget.series.days.length;
    if (n < 2) return;
    final step = (width - ActivityChartPainter.left - ActivityChartPainter.right) / (n - 1);
    final i = ((local.dx - ActivityChartPainter.left) / step).round().clamp(0, n - 1);
    if (i != _hover) setState(() => _hover = i);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = (width * 250 / 720).clamp(200.0, 320.0);
        return MouseRegion(
          onHover: (e) => _pick(e.localPosition, width),
          onExit: (_) => setState(() => _hover = null),
          child: GestureDetector(
            onTapDown: (d) => _pick(d.localPosition, width),
            onHorizontalDragUpdate: (d) => _pick(d.localPosition, width),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: Size(width, height),
                  painter: ActivityChartPainter(
                    series: widget.series,
                    labels: [for (final d in widget.series.days) adminShortDay(context, d)],
                    showPosts: widget.showPosts,
                    showUsers: widget.showUsers,
                    hover: _hover,
                    primary: colors.primary,
                    fg: colors.fg,
                    muted: colors.muted,
                    line: colors.line,
                    bg: colors.bg,
                  ),
                ),
                if (_hover != null) _ChartTooltip(series: widget.series, index: _hover!, width: width),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ChartTooltip extends StatelessWidget {
  const _ChartTooltip({required this.series, required this.index, required this.width});
  final ChartSeries series;
  final int index;
  final double width;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final n = series.days.length;
    final x = ActivityChartPainter.left + index * (width - ActivityChartPainter.left - ActivityChartPainter.right) / (n - 1);
    final right = x / width > 0.7;
    Widget dot(Color c) => Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle));
    return Positioned(
      top: 16,
      left: right ? null : x + 12,
      right: right ? width - x + 12 : null,
      child: IgnorePointer(
        child: Container(
          width: 200,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.line),
            boxShadow: [BoxShadow(color: colors.fg.withValues(alpha: 0.12), blurRadius: 16)],
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(fontSize: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(adminLongDay(context, series.days[index]), style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Row(children: [dot(colors.primary), const SizedBox(width: 8), Text('${l10n.adminChartPosts} : ${series.posts[index]}')]),
                Row(children: [dot(colors.fg), const SizedBox(width: 8), Text('${l10n.adminChartUsers} : ${series.users[index]}')]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ActivityChartPainter extends CustomPainter {
  ActivityChartPainter({
    required this.series,
    required this.labels,
    required this.showPosts,
    required this.showUsers,
    required this.hover,
    required this.primary,
    required this.fg,
    required this.muted,
    required this.line,
    required this.bg,
  });

  /// Marges autour de la zone de tracé (maquette `CH`).
  static const left = 34.0, right = 14.0, top = 14.0, bottom = 30.0;

  final ChartSeries series;
  final List<String> labels;
  final bool showPosts;
  final bool showUsers;
  final int? hover;
  final Color primary, fg, muted, line, bg;

  @override
  void paint(Canvas canvas, Size size) {
    final n = series.days.length;
    if (n < 2) return;
    final visible = [if (showPosts) ...series.posts, if (showUsers) ...series.users];
    final max = niceMax(visible.fold(1, (a, b) => a > b ? a : b));
    double x(int i) => left + i * (size.width - left - right) / (n - 1);
    double y(num v) => top + (1 - v / max) * (size.height - top - bottom);

    _grid(canvas, size, max, y);
    for (var i = 0; i < n; i++) {
      if (i.isOdd || i == n - 1) _text(canvas, labels[i], Offset(x(i), size.height - 22), center: true);
    }
    if (showPosts) _posts(canvas, x, y, size);
    if (showUsers) _users(canvas, x, y);
    if (hover != null) _hoverMarks(canvas, x(hover!), y, size);
  }

  void _grid(Canvas canvas, Size size, int max, double Function(num) y) {
    final paint = Paint()
      ..color = line
      ..strokeWidth = 1;
    for (var g = 0; g <= 4; g++) {
      final v = max * g / 4;
      final yy = y(v);
      if (g == 0) {
        canvas.drawLine(Offset(left, yy), Offset(size.width - right, yy), paint);
      } else {
        _dashed(canvas, Path()..moveTo(left, yy)..lineTo(size.width - right, yy), paint, 3, 4);
      }
      _text(canvas, v % 1 == 0 ? '${v.toInt()}' : v.toStringAsFixed(1), Offset(left - 8, yy - 7), alignRight: true);
    }
  }

  void _posts(Canvas canvas, double Function(int) x, double Function(num) y, Size size) {
    final path = Path()..moveTo(x(0), y(series.posts[0]));
    for (var i = 1; i < series.posts.length; i++) {
      path.lineTo(x(i), y(series.posts[i]));
    }
    final area = Path.from(path)
      ..lineTo(x(series.posts.length - 1), y(0))
      ..lineTo(x(0), y(0))
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, top),
          Offset(0, size.height - bottom),
          [primary.withValues(alpha: 0.28), primary.withValues(alpha: 0)],
        ),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = primary
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  void _users(Canvas canvas, double Function(int) x, double Function(num) y) {
    final path = Path()..moveTo(x(0), y(series.users[0]));
    for (var i = 1; i < series.users.length; i++) {
      path.lineTo(x(i), y(series.users[i]));
    }
    final paint = Paint()
      ..color = fg
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    _dashed(canvas, path, paint, 6, 5);
  }

  void _hoverMarks(Canvas canvas, double hx, double Function(num) y, Size size) {
    canvas.drawLine(Offset(hx, top), Offset(hx, size.height - bottom), Paint()..color = muted);
    final ring = Paint()
      ..color = bg
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    if (showPosts) {
      final c = Offset(hx, y(series.posts[hover!]));
      canvas.drawCircle(c, 5, Paint()..color = primary);
      canvas.drawCircle(c, 5, ring);
    }
    if (showUsers) {
      final c = Offset(hx, y(series.users[hover!]));
      canvas.drawCircle(c, 4.5, Paint()..color = fg);
      canvas.drawCircle(c, 4.5, ring);
    }
  }

  /// Trace [path] en pointillés (tirets de [dash], espaces de [gap]).
  void _dashed(Canvas canvas, Path path, Paint paint, double dash, double gap) {
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  void _text(Canvas canvas, String text, Offset at, {bool center = false, bool alignRight = false}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontSize: 11, color: muted)),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = center ? at.dx - tp.width / 2 : (alignRight ? at.dx - tp.width : at.dx);
    tp.paint(canvas, Offset(dx, at.dy));
  }

  @override
  bool shouldRepaint(ActivityChartPainter old) =>
      old.series != series ||
      old.showPosts != showPosts ||
      old.showUsers != showUsers ||
      old.hover != hover ||
      old.primary != primary ||
      old.fg != fg ||
      old.labels.join() != labels.join();
}
