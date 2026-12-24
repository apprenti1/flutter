import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/media_carousel.dart';
import '../../../../core/widgets/network_media.dart';
import '../../../../core/widgets/video_auto_player.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/post_providers.dart';

/// Plein écran d'un post (DET-09, galerie du sujet §2.3) : balayer pour
/// changer de média, pincer ou toucher deux fois pour zoomer (`InteractiveViewer`).
Future<void> openLightbox(BuildContext context, String postId, int index) {
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => Lightbox(postId: postId, initialIndex: index),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
    ),
  );
}

class Lightbox extends ConsumerStatefulWidget {
  const Lightbox({super.key, required this.postId, this.initialIndex = 0});

  final String postId;
  final int initialIndex;

  @override
  ConsumerState<Lightbox> createState() => _LightboxState();
}

class _LightboxState extends ConsumerState<Lightbox> {
  late final _controller = PageController(initialPage: widget.initialIndex);
  late final _page = ValueNotifier(widget.initialIndex);

  /// Pendant un zoom, le balayage sert à se déplacer dans l'image, pas à changer de page.
  final _zoomed = ValueNotifier(false);

  @override
  void dispose() {
    _controller.dispose();
    _page.dispose();
    _zoomed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = ref.watch(postMediaProvider(widget.postId)).items;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(page: _page, count: media.length),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: _zoomed,
                builder: (context, zoomed, _) => PageView.builder(
                  controller: _controller,
                  physics: zoomed ? const NeverScrollableScrollPhysics() : const PageScrollPhysics(),
                  itemCount: media.length,
                  onPageChanged: (i) => _page.value = i,
                  itemBuilder: (context, i) => _ZoomablePage(media: media[i], onZoomChanged: (z) => _zoomed.value = z),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder(
              valueListenable: _page,
              builder: (context, i, _) => CarouselDots(count: media.length, index: i),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(context.l10n.postLightboxHint, style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.page, required this.count});

  final ValueNotifier<int> page;
  final int count;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          IconButton(
            tooltip: context.l10n.commonClose,
            icon: const Icon(Icons.close, color: Colors.white, size: 28),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: page,
              builder: (context, i, _) => Text(
                '${i + 1}/$count',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

/// Une image zoomable (pincer, ou double-tap : ×2,5 à l'endroit touché, puis
/// retour). Les vidéos se lisent sans zoom.
class _ZoomablePage extends StatefulWidget {
  const _ZoomablePage({required this.media, required this.onZoomChanged});

  final Media media;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomablePage> createState() => _ZoomablePageState();
}

class _ZoomablePageState extends State<_ZoomablePage> {
  final _transform = TransformationController();
  Offset _tapPosition = Offset.zero;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  bool get _isZoomed => _transform.value.getMaxScaleOnAxis() > 1.01;

  void _toggleZoom() {
    if (_isZoomed) {
      _transform.value = Matrix4.identity();
    } else {
      const scale = 2.5;
      final p = _tapPosition;
      // Agrandit autour du point touché.
      _transform.value = Matrix4.identity()
        ..translateByDouble(-p.dx * (scale - 1), -p.dy * (scale - 1), 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
    }
    widget.onZoomChanged(_isZoomed);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.media.isVideo) return Center(child: AspectRatio(aspectRatio: widget.media.aspectRatio, child: VideoAutoPlayer(media: widget.media, fit: BoxFit.contain)));
    return GestureDetector(
      onDoubleTapDown: (d) => _tapPosition = d.localPosition,
      onDoubleTap: _toggleZoom,
      child: InteractiveViewer(
        transformationController: _transform,
        minScale: 1,
        maxScale: 5,
        onInteractionEnd: (_) => widget.onZoomChanged(_isZoomed),
        child: SizedBox.expand(child: NetworkMedia(url: widget.media.url, fit: BoxFit.contain)),
      ),
    );
  }
}
