import 'package:material_ui/material_ui.dart';

/// Cœur qui grossit puis s'efface au centre du média après un double-tap
/// (micro-interaction FEED-11). Chaque `trigger.value++` relance l'animation.
class HeartBurst extends StatefulWidget {
  const HeartBurst({super.key, required this.trigger, this.size = 96});

  final ValueNotifier<int> trigger;
  final double size;

  @override
  State<HeartBurst> createState() => _HeartBurstState();
}

class _HeartBurstState extends State<HeartBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );

  // 0 → 1,2 → 1 puis disparition : une courbe par effet.
  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 0.2, end: 1.2).chain(CurveTween(curve: Curves.easeOutBack)), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 15),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 50),
  ]).animate(_controller);
  late final Animation<double> _opacity = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 15),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 50),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 35),
  ]).animate(_controller);

  @override
  void initState() {
    super.initState();
    widget.trigger.addListener(_play);
  }

  void _play() => _controller.forward(from: 0);

  @override
  void dispose() {
    widget.trigger.removeListener(_play);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: FadeTransition(
          opacity: _opacity,
          child: ScaleTransition(
            scale: _scale,
            child: Icon(
              Icons.favorite,
              size: widget.size,
              color: Colors.white,
              shadows: const [Shadow(blurRadius: 18, color: Colors.black38)],
            ),
          ),
        ),
      ),
    );
  }
}
