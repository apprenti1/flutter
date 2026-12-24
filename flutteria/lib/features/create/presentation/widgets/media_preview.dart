import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/theme/spot_colors.dart';
import '../../../../domain/usecases/usecases.dart';
import '../providers/create_providers.dart';

/// Aperçu d'un média local : photo (annotée si elle l'est) ou vidéo en boucle.
class DraftMediaView extends StatelessWidget {
  const DraftMediaView({super.key, required this.media, this.fit = BoxFit.cover});

  final DraftMedia media;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (media.isVideo) return DraftVideoPreview(key: ValueKey(media.id), media: media, fit: fit);
    return Image.memory(
      media.displayBytes!,
      fit: fit,
      gaplessPlayback: true, // pas de clignotement quand l'image annotée arrive
      width: double.infinity,
      height: double.infinity,
    );
  }
}

/// Premier média du post (desktop, étapes 3 et 4 ; vignette de l'étape 4).
class FirstMediaPreview extends ConsumerWidget {
  const FirstMediaPreview({super.key, this.fit = BoxFit.contain});
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = ref.watch(createPostProvider.select((s) => s.media.isEmpty ? null : s.media.first));
    if (first == null) return const SizedBox.shrink();
    return DraftMediaView(media: first, fit: fit);
  }
}

/// Vidéo locale lue en boucle sans le son, avec sa durée en haut à gauche.
///
/// Sur mobile, la première image affichée est capturée (RepaintBoundary) et
/// gardée comme poster : le serveur sans ffmpeg exige un poster (décision 12).
/// Petit StatefulWidget : il possède le contrôleur vidéo (état local, pas global).
class DraftVideoPreview extends ConsumerStatefulWidget {
  const DraftVideoPreview({super.key, required this.media, this.fit = BoxFit.cover});

  final DraftMedia media;
  final BoxFit fit;

  @override
  ConsumerState<DraftVideoPreview> createState() => _DraftVideoPreviewState();
}

class _DraftVideoPreviewState extends ConsumerState<DraftVideoPreview> {
  late final VideoPlayerController _controller;
  final _frameKey = GlobalKey();
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    final file = widget.media.file;
    _controller = kIsWeb
        ? VideoPlayerController.networkUrl(Uri.parse(file.path))
        : VideoPlayerController.file(File(file.path));
    _controller
        .initialize()
        .then((_) async {
          if (!mounted) return;
          await _controller.setVolume(0);
          await _controller.setLooping(true);
          await _controller.play();
          if (!mounted) return;
          setState(() => _ready = true);
          if (!kIsWeb && widget.media.posterBytes == null) {
            Future.delayed(const Duration(milliseconds: 600), _capturePoster);
          }
        })
        .catchError((_) {});
  }

  /// Capture l'image affichée ; ignorée si elle est noire (texture pas prête).
  Future<void> _capturePoster() async {
    final boundary = _frameKey.currentContext?.findRenderObject();
    if (!mounted || boundary is! RenderRepaintBoundary) return;
    try {
      final image = await boundary.toImage(pixelRatio: 1.5);
      final raw = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (raw == null || png == null || _isBlack(raw.buffer.asUint8List())) return;
      if (mounted) ref.read(createPostProvider.notifier).setPoster(widget.media.id, png.buffer.asUint8List());
    } catch (_) {
      // Pas de capture possible : la file enverra une image de remplacement.
    }
  }

  static bool _isBlack(Uint8List rgba) {
    var sum = 0, n = 0;
    for (var i = 0; i < rgba.length; i += 4 * 97) {
      sum += rgba[i] + rgba[i + 1] + rgba[i + 2];
      n++;
    }
    return n == 0 || sum / (n * 3) < 8;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = _controller.value.size;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: Colors.black, child: _ready ? _video(size) : const SizedBox.shrink()),
        Positioned(top: 12, left: 12, child: DurationBadge(duration: widget.media.duration)),
      ],
    );
  }

  Widget _video(Size size) => RepaintBoundary(
    key: _frameKey,
    child: FittedBox(
      fit: widget.fit,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(width: size.width, height: size.height, child: VideoPlayer(_controller)),
    ),
  );
}

/// Pastille « 🎥 0:12 » d'une vidéo.
class DurationBadge extends StatelessWidget {
  const DurationBadge({super.key, required this.duration});
  final Duration? duration;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.videocam, size: 13, color: Colors.white),
        const SizedBox(width: 4),
        Text(
          formatDuration(duration ?? Duration.zero),
          style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

/// Vignette d'un média (bandes de l'étape 1 et 2) : photo, poster ou icône vidéo.
class MediaThumb extends StatelessWidget {
  const MediaThumb({super.key, required this.media, this.size = const Size(64, 80)});

  final DraftMedia media;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final bytes = media.isVideo ? media.posterBytes : media.displayBytes;
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          bytes != null
              ? Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true, cacheWidth: 200)
              : ColoredBox(
                  color: context.colors.surface2,
                  child: Icon(Icons.videocam, color: context.colors.muted, size: 22),
                ),
          if (media.isVideo)
            Positioned(right: 4, bottom: 2, child: _ThumbLabel(text: formatDuration(media.duration ?? Duration.zero))),
          if (media.strokes.isNotEmpty)
            const Positioned(left: 4, top: 2, child: Icon(Icons.brush, size: 13, color: Colors.white)),
        ],
      ),
    );
  }
}

class _ThumbLabel extends StatelessWidget {
  const _ThumbLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.play_arrow, size: 11, color: Colors.white),
      Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          shadows: [Shadow(blurRadius: 3)],
        ),
      ),
    ],
  );
}
