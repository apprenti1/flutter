import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Mesure la part visible (0 à 1) de [child] à l'écran et appelle
/// [onVisibilityChanged] quand elle change.
///
/// Approche simple, sans paquet : après chaque défilement d'un `Scrollable`
/// parent (liste, PageView, même imbriqués) et après chaque affichage, on
/// compare le rectangle du widget à celui de l'écran.
class VisibilityListener extends StatefulWidget {
  const VisibilityListener({super.key, required this.onVisibilityChanged, required this.child});

  final ValueChanged<double> onVisibilityChanged;
  final Widget child;

  @override
  State<VisibilityListener> createState() => _VisibilityListenerState();
}

class _VisibilityListenerState extends State<VisibilityListener> {
  final _positions = <ScrollPosition>[];
  double _last = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _detach();
    // Tous les Scrollable parents (ex. PageView horizontal dans une liste verticale).
    var scrollable = Scrollable.maybeOf(context);
    while (scrollable != null) {
      _positions.add(scrollable.position..addListener(_schedule));
      scrollable = Scrollable.maybeOf(scrollable.context);
    }
    _schedule();
  }

  void _detach() {
    for (final p in _positions) {
      p.removeListener(_schedule);
    }
    _positions.clear();
  }

  @override
  void didUpdateWidget(VisibilityListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  /// Mesure après la prochaine image (la mise en page doit être terminée).
  void _schedule() => SchedulerBinding.instance.addPostFrameCallback((_) => _measure());

  void _measure() {
    if (!mounted) return;
    final box = context.findRenderObject();
    var fraction = 0.0;
    // TickerMode désactivé = onglet caché par l'IndexedStack du shell.
    if (box is RenderBox && box.hasSize && box.attached && TickerMode.valuesOf(context).enabled) {
      final rect = box.localToGlobal(Offset.zero) & box.size;
      final screen = Offset.zero & MediaQuery.sizeOf(context);
      final visible = rect.intersect(screen);
      final area = rect.width * rect.height;
      if (area > 0 && !visible.isEmpty && visible.width > 0 && visible.height > 0) {
        fraction = (visible.width * visible.height / area).clamp(0.0, 1.0);
      }
    }
    if ((fraction - _last).abs() > 0.01) {
      _last = fraction;
      widget.onVisibilityChanged(fraction);
    }
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
