import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/media_carousel.dart';
import '../providers/interaction_providers.dart';
import '../providers/post_providers.dart';
import 'guarded_action.dart';
import 'heart_burst.dart';

/// Carrousel des médias d'un post avec le double-tap J'aime et son cœur.
///
/// [page] est partagé avec les points de position ([CarouselDots]) placés
/// ailleurs dans la carte. [onTapMedia] : tap simple sur le média `i`.
class PostMedia extends ConsumerStatefulWidget {
  const PostMedia({
    super.key,
    required this.postId,
    required this.page,
    this.onTapMedia,
    this.heroTag,
    this.fit = BoxFit.cover,
    this.showCounter = true,
    this.videoProgressOnly = false,
  });

  final String postId;
  final ValueNotifier<int> page;
  final ValueChanged<int>? onTapMedia;
  final String? heroTag;
  final BoxFit fit;
  final bool showCounter;

  /// Vidéos : seulement la barre de progression (Immersif).
  final bool videoProgressOnly;

  @override
  ConsumerState<PostMedia> createState() => _PostMediaState();
}

class _PostMediaState extends ConsumerState<PostMedia> {
  late final PageController _controller = PageController(initialPage: widget.page.value);
  final _burst = ValueNotifier(0);

  @override
  void dispose() {
    _controller.dispose();
    _burst.dispose();
    super.dispose();
  }

  /// FEED-11 : le cœur s'anime toujours ; l'appel ne part que si pas encore aimé.
  void _onDoubleTap() {
    _burst.value++;
    guarded(context, () => ref.read(postActionsProvider).likeOnly(widget.postId));
  }

  @override
  Widget build(BuildContext context) {
    final media = ref.watch(postMediaProvider(widget.postId)).items;
    if (media.isEmpty) return const ColoredBox(color: Colors.black12);
    return Stack(
      fit: StackFit.expand,
      children: [
        ValueListenableBuilder(
          valueListenable: widget.page,
          builder: (context, index, _) => MediaCarousel(
            media: media,
            controller: _controller,
            currentIndex: index,
            fit: widget.fit,
            heroTag: widget.heroTag,
            showCounter: widget.showCounter,
            videoProgressOnly: widget.videoProgressOnly,
            onPageChanged: (i) => widget.page.value = i,
            onTap: widget.onTapMedia,
            onDoubleTap: _onDoubleTap,
          ),
        ),
        HeartBurst(trigger: _burst),
      ],
    );
  }
}
