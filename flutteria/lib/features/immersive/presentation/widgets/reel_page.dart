import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/media_carousel.dart';
import '../../../../core/widgets/video_auto_player.dart';
import '../../../post/presentation/providers/post_providers.dart';
import '../../../post/presentation/widgets/post_media.dart';
import 'reel_overlay.dart';

/// Un post en plein écran dans l'Immersif mobile (maquette `reelHtml`) :
/// médias à balayer horizontalement, dégradé, actions à droite, infos en bas.
/// Tap sur le média = couper / remettre le son.
class ReelPage extends ConsumerStatefulWidget {
  const ReelPage({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<ReelPage> createState() => _ReelPageState();
}

class _ReelPageState extends ConsumerState<ReelPage> {
  final _page = ValueNotifier(0);

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = ref.watch(postMediaProvider(widget.postId).select((m) => m.items.length));
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Stack(
      fit: StackFit.expand,
      children: [
        PostMedia(
          postId: widget.postId,
          page: _page,
          showCounter: false,
          videoProgressOnly: true,
          onTapMedia: (_) => ref.read(videoMutedProvider.notifier).toggle(),
        ),
        const IgnorePointer(child: _Scrim()),
        Positioned(
          top: MediaQuery.paddingOf(context).top + 64,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Center(
              child: ValueListenableBuilder(
                valueListenable: _page,
                builder: (context, i, _) => CarouselDots(count: count, index: i),
              ),
            ),
          ),
        ),
        Positioned(right: 4, bottom: 64 + bottom, child: ReelActions(postId: widget.postId)),
        Positioned(left: 14, right: 76, bottom: 24 + bottom, child: ReelInfo(postId: widget.postId)),
      ],
    );
  }
}

/// Dégradé sombre en haut et en bas pour lire le texte blanc.
class _Scrim extends StatelessWidget {
  const _Scrim();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x66000000), Color(0x00000000), Color(0x00000000), Color(0xB3000000)],
          stops: [0, 0.18, 0.55, 1],
        ),
      ),
    );
  }
}

/// Version desktop (maquette `immItemHTML`) : lecteur 9:16 arrondi au centre,
/// infos en bas du lecteur, boutons ronds à sa droite.
class ReelPageDesktop extends ConsumerStatefulWidget {
  const ReelPageDesktop({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<ReelPageDesktop> createState() => _ReelPageDesktopState();
}

class _ReelPageDesktopState extends ConsumerState<ReelPageDesktop> {
  final _page = ValueNotifier(0);

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = ref.watch(postMediaProvider(widget.postId).select((m) => m.items.length));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AspectRatio(
            aspectRatio: 9 / 16,
            child: Material(
              color: Colors.black,
              elevation: 12,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PostMedia(postId: widget.postId, page: _page, showCounter: false),
                  const IgnorePointer(child: _Scrim()),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ReelInfo(postId: widget.postId, compact: true),
                        const SizedBox(height: 12),
                        Center(
                          child: ValueListenableBuilder(
                            valueListenable: _page,
                            builder: (context, i, _) => CarouselDots(count: count, index: i),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Padding(padding: const EdgeInsets.only(bottom: 40), child: ReelActions(postId: widget.postId, round: true)),
        ],
      ),
    );
  }
}
