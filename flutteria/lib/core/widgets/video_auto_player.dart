import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../domain/entities/entities.dart';
import '../../domain/usecases/format.dart';
import '../l10n/l10n.dart';
import '../router/tab_events.dart';
import 'network_media.dart';
import 'visibility_listener.dart';

/// Son des vidéos, conservé pendant la session (MEDIA-09). Muet par défaut.
class VideoMutedNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

final videoMutedProvider = NotifierProvider<VideoMutedNotifier, bool>(VideoMutedNotifier.new);

/// Vidéo qui démarre seule, sans le son, quand elle est visible à 60 % ou plus,
/// et se met en pause sinon (MEDIA-09). Une seule vidéo joue à la fois.
/// Affiche le poster tant qu'elle n'est pas prête (MEDIA-10), un bouton son,
/// une barre de progression et la durée restante. Lecture en boucle.
class VideoAutoPlayer extends ConsumerStatefulWidget {
  const VideoAutoPlayer({
    super.key,
    required this.media,
    this.fit = BoxFit.cover,
    this.showControls = true,
    this.progressOnly = false,
  });

  final Media media;
  final BoxFit fit;
  final bool showControls;

  /// Seulement la barre de progression (Immersif : son et durée sont
  /// déjà affichés par l'écran, en haut à droite).
  final bool progressOnly;

  @override
  ConsumerState<VideoAutoPlayer> createState() => _VideoAutoPlayerState();
}

class _VideoAutoPlayerState extends ConsumerState<VideoAutoPlayer> {
  /// La vidéo en cours de lecture dans toute l'app (une seule à la fois).
  static _VideoAutoPlayerState? _playing;

  VideoPlayerController? _controller;
  bool _visible = false;
  bool _failed = false;

  Future<void> _ensureController() async {
    if (_controller != null || _failed) return;
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.media.url));
    _controller = controller;
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(ref.read(videoMutedProvider) ? 0 : 1);
      if (mounted) setState(() {});
      _sync();
    } catch (_) {
      if (mounted) setState(() => _failed = true); // poster + ▶, pas de crash
    }
  }

  /// Joue si visible, sinon pause.
  void _sync() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (_visible) {
      if (_playing != this) _playing?._pause();
      _playing = this;
      c.play();
    } else {
      _pause();
    }
  }

  void _pause() {
    _controller?.pause();
    if (_playing == this) _playing = null;
  }

  void _onVisibility(double fraction) {
    _visible = fraction >= 0.6;
    if (_visible) _ensureController();
    _sync();
  }

  @override
  void dispose() {
    if (_playing == this) _playing = null;
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Changement d'onglet : pause immédiate (NAV).
    ref.listen(tabEventProvider, (_, event) {
      if (event?.kind == TabEventKind.left) _pause();
    });
    ref.listen(videoMutedProvider, (_, muted) => _controller?.setVolume(muted ? 0 : 1));
    final c = _controller;
    final ready = c != null && c.value.isInitialized;
    return VisibilityListener(
      onVisibilityChanged: _onVisibility,
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetworkMedia(url: widget.media.posterUrl, fit: widget.fit, fallbackIcon: Icons.play_circle_outline),
          if (ready) _VideoView(controller: c, fit: widget.fit),
          if (!ready && _failed) const Center(child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 56)),
          if (ready && widget.showControls) _VideoControls(controller: c, progressOnly: widget.progressOnly),
        ],
      ),
    );
  }
}

class _VideoView extends StatelessWidget {
  const _VideoView({required this.controller, required this.fit});

  final VideoPlayerController controller;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final size = controller.value.size;
    return ClipRect(
      child: FittedBox(
        fit: fit,
        child: SizedBox(width: size.width, height: size.height, child: VideoPlayer(controller)),
      ),
    );
  }
}

/// Durée restante (en haut à gauche), bouton son et barre de progression.
class _VideoControls extends ConsumerWidget {
  const _VideoControls({required this.controller, this.progressOnly = false});

  final VideoPlayerController controller;
  final bool progressOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = ref.watch(videoMutedProvider);
    final l10n = context.l10n;
    return Stack(
      children: [
        if (!progressOnly)
          Positioned(
            left: 10,
            top: 10,
            child: ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, value, _) => _Pill(text: formatDuration(value.duration - value.position)),
            ),
          ),
        if (!progressOnly)
          Positioned(
            right: 10,
            bottom: 14,
            child: Material(
              color: Colors.black54,
              shape: const CircleBorder(),
              child: IconButton(
                iconSize: 18,
                color: Colors.white,
                tooltip: muted ? l10n.coreUnmute : l10n.coreMute,
                icon: Icon(muted ? Icons.volume_off : Icons.volume_up),
                onPressed: ref.read(videoMutedProvider.notifier).toggle,
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: VideoProgressIndicator(
            controller,
            allowScrubbing: true,
            padding: EdgeInsets.zero,
            colors: const VideoProgressColors(
              playedColor: Colors.white,
              bufferedColor: Colors.white38,
              backgroundColor: Colors.white12,
            ),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(999)),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
