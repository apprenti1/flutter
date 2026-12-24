// Visionneuse des médias d'un post (photos et vidéos) : flèches, compteur,
// vignettes, badge « Masqué ». Réutilisée par l'aperçu et les signalements.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/widgets/network_media.dart';
import '../../../../../core/widgets/video_auto_player.dart';
import '../../../../../domain/entities/entities.dart';

class MediaViewer extends StatefulWidget {
  const MediaViewer({super.key, required this.post, this.height = 288});

  final Post post;
  final double height;

  @override
  State<MediaViewer> createState() => _MediaViewerState();
}

class _MediaViewerState extends State<MediaViewer> {
  /// Média affiché (état local de la visionneuse).
  int _index = 0;

  void _go(int i) => setState(() => _index = (i + widget.post.media.length) % widget.post.media.length);

  @override
  Widget build(BuildContext context) {
    final media = widget.post.media;
    if (media.isEmpty) {
      return SizedBox(height: widget.height, child: const NetworkMedia(url: null));
    }
    final i = _index.clamp(0, media.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: widget.height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _MainMedia(post: widget.post, index: i, onGo: _go),
          ),
        ),
        if (media.length > 1) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (var k = 0; k < media.length; k++) _Thumb(media: media[k], selected: k == i, onTap: () => _go(k))],
          ),
        ],
      ],
    );
  }
}

class _MainMedia extends StatelessWidget {
  const _MainMedia({required this.post, required this.index, required this.onGo});
  final Post post;
  final int index;
  final ValueChanged<int> onGo;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final m = post.media[index];
    final n = post.media.length;
    return Container(
      color: colors.surface2,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: KeyedSubtree(
              key: ValueKey(m.url),
              child: m.isVideo ? VideoAutoPlayer(media: m, fit: BoxFit.contain) : NetworkMedia(url: m.url, fit: BoxFit.contain),
            ),
          ),
          if (m.isVideo)
            Positioned(
              left: 12,
              top: 12,
              child: _Pill(icon: Icons.videocam, text: l10n.adminSec((m.durationSec ?? 0).round())),
            ),
          if (n > 1) ...[
            Positioned(right: 12, top: 12, child: _Pill(text: '${index + 1}/$n')),
            Positioned(left: 8, top: 0, bottom: 0, child: Center(child: _Arrow(icon: Icons.chevron_left, tooltip: l10n.adminMediaPrev, onTap: () => onGo(index - 1)))),
            Positioned(right: 8, top: 0, bottom: 0, child: Center(child: _Arrow(icon: Icons.chevron_right, tooltip: l10n.adminMediaNext, onTap: () => onGo(index + 1)))),
          ],
          if (post.hidden)
            Positioned(
              left: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: colors.like, borderRadius: BorderRadius.circular(99)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.visibility_off, size: 13, color: colors.bg),
                    const SizedBox(width: 4),
                    Text(l10n.adminBadgeHidden, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colors.bg)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({this.icon, required this.text});
  final IconData? icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(99)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 13, color: Colors.white), const SizedBox(width: 4)],
        Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
      ],
    ),
  );
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: tooltip,
    onPressed: onTap,
    icon: Icon(icon),
    style: IconButton.styleFrom(backgroundColor: context.colors.bg.withValues(alpha: 0.9), foregroundColor: context.colors.fg),
  );
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.media, required this.selected, required this.onTap});
  final Media media;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: selected ? 1 : 0.7,
      child: Container(
        width: 56,
        height: 56,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? context.colors.primary : Colors.transparent, width: 2),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            NetworkMedia(url: media.thumbnailUrl),
            if (media.isVideo) const Center(child: Icon(Icons.play_arrow, color: Colors.white, shadows: [Shadow(blurRadius: 4)])),
          ],
        ),
      ),
    ),
  );
}

/// Vignette carrée d'un post dans une table (▶ si vidéo, nombre de médias).
class PostThumb extends StatelessWidget {
  const PostThumb({super.key, required this.post, this.size = 48});
  final Post post;
  final double size;

  @override
  Widget build(BuildContext context) {
    const badge = TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white);
    final scrim = Colors.black.withValues(alpha: 0.6);
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: context.colors.surface2, borderRadius: BorderRadius.circular(8)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(opacity: post.hidden ? 0.5 : 1, child: NetworkMedia(url: post.thumbnailUrl)),
          if (post.hasVideo)
            Positioned(
              left: 2,
              bottom: 2,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(color: scrim, shape: BoxShape.circle),
                child: const Icon(Icons.play_arrow, size: 11, color: Colors.white),
              ),
            ),
          if (post.media.length > 1)
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(color: scrim, borderRadius: BorderRadius.circular(4)),
                child: Text('${post.media.length}', style: badge),
              ),
            ),
        ],
      ),
    );
  }
}
