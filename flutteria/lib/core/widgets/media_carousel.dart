import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';
import '../theme/spot_colors.dart';
import 'network_media.dart';
import 'video_auto_player.dart';

/// Carrousel horizontal des médias d'un post (photos et vidéos), avec le
/// compteur « 1/3 » en haut à droite. Les points sont un widget à part
/// ([CarouselDots]) pour les placer dans la rangée d'actions comme la maquette.
class MediaCarousel extends StatelessWidget {
  const MediaCarousel({
    super.key,
    required this.media,
    this.controller,
    this.onPageChanged,
    this.onTap,
    this.onDoubleTap,
    this.heroTag,
    this.fit = BoxFit.cover,
    this.showCounter = true,
    this.currentIndex = 0,
    this.videoProgressOnly = false,
  });

  final List<Media> media;
  final PageController? controller;
  final ValueChanged<int>? onPageChanged;

  /// Tap sur le média affiché (index), ex. ouvrir le plein écran.
  final ValueChanged<int>? onTap;

  /// Double-tap : J'aime (FEED-11), géré par la zone A.
  final VoidCallback? onDoubleTap;

  /// Tag Hero du premier média (`post-media-<postId>`, FEED-06).
  final String? heroTag;
  final BoxFit fit;
  final bool showCounter;

  /// Index affiché par le compteur (fourni par le parent qui suit la page).
  final int currentIndex;

  /// Vidéos : seulement la barre de progression (Immersif).
  final bool videoProgressOnly;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: controller,
          itemCount: media.length,
          onPageChanged: onPageChanged,
          itemBuilder: (context, i) => GestureDetector(
            onTap: onTap == null ? null : () => onTap!(i),
            onDoubleTap: onDoubleTap,
            child: _MediaPage(media: media[i], fit: fit, heroTag: i == 0 ? heroTag : null, progressOnly: videoProgressOnly),
          ),
        ),
        if (showCounter && media.length > 1)
          Positioned(top: 12, right: 12, child: _Counter(text: '${currentIndex + 1}/${media.length}')),
      ],
    );
  }
}

class _MediaPage extends StatelessWidget {
  const _MediaPage({required this.media, required this.fit, this.heroTag, this.progressOnly = false});

  final Media media;
  final BoxFit fit;
  final String? heroTag;
  final bool progressOnly;

  @override
  Widget build(BuildContext context) {
    final child = media.isVideo
        ? VideoAutoPlayer(media: media, fit: fit, progressOnly: progressOnly)
        : NetworkMedia(url: media.url, fit: fit);
    if (heroTag == null) return child;
    return Hero(
      tag: heroTag!,
      // Pendant le vol, une vidéo est remplacée par son poster : le lecteur
      // n'est pas encore prêt et donnerait une image noire (web surtout).
      flightShuttleBuilder: media.isVideo
          ? (_, _, _, _, _) => NetworkMedia(url: media.posterUrl, fit: fit)
          : null,
      child: child,
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

/// Points de position du carrousel (le point actif prend la couleur d'action).
class CarouselDots extends StatelessWidget {
  const CarouselDots({super.key, required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (count <= 1) return const SizedBox.shrink();
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == index ? colors.primary : colors.line,
            ),
          ),
      ],
    );
  }
}
