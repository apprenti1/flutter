import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';
import '../../domain/usecases/format.dart';
import 'network_media.dart';
import 'pending_sync_badge.dart';

/// Vignette carrée d'un post dans une grille (profil, spot, Explorer) :
/// badge ▶ + durée pour une vidéo, icône « plusieurs » pour un carrousel.
class PostGridTile extends StatelessWidget {
  const PostGridTile({super.key, required this.post, this.onTap, this.heroTag});

  final Post post;
  final VoidCallback? onTap;

  /// Tag Hero facultatif (ex. `post-media-<id>`, FEED-06).
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    Widget image = NetworkMedia(url: post.thumbnailUrl);
    if (heroTag != null) image = Hero(tag: heroTag!, child: image);
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          image,
          Positioned(top: 6, right: 6, child: _TileBadge(post: post)),
          if (post.pendingSync) const Positioned(left: 6, bottom: 6, child: PendingSyncBadge(compact: true)),
          if (post.hidden)
            const Positioned(left: 6, top: 6, child: Icon(Icons.visibility_off, color: Colors.white, size: 18)),
        ],
      ),
    );
  }
}

class _TileBadge extends StatelessWidget {
  const _TileBadge({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    const shadow = [Shadow(blurRadius: 4, color: Colors.black54)];
    final video = post.media.where((m) => m.isVideo).firstOrNull;
    if (video != null) {
      final seconds = video.durationSec?.round();
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20, shadows: shadow),
          if (seconds != null)
            Text(
              formatDuration(Duration(seconds: seconds)),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, shadows: shadow),
            ),
        ],
      );
    }
    if (post.media.length > 1) {
      return const Icon(Icons.collections_outlined, color: Colors.white, size: 18, shadows: shadow);
    }
    return const SizedBox.shrink();
  }
}
