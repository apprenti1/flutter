import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/media_carousel.dart';
import '../../../feed/presentation/providers/feed_providers.dart';
import '../widgets/comment_composer.dart';
import '../widgets/guarded_action.dart';
import '../widgets/lightbox.dart';
import '../widgets/post_media.dart';
import '../providers/post_providers.dart';
import 'post_detail_panel.dart';

/// Page Post sur desktop (maquette `renderDetail`) : grande modale avec le
/// média à gauche et les infos à droite, flèches précédent / suivant dans
/// l'ordre du fil, Échap ou ✕ pour fermer.
class PostDetailDesktop extends ConsumerStatefulWidget {
  const PostDetailDesktop({super.key, required this.postId, this.focusComments = false});

  final String postId;
  final bool focusComments;

  @override
  ConsumerState<PostDetailDesktop> createState() => _PostDetailDesktopState();
}

class _PostDetailDesktopState extends ConsumerState<PostDetailDesktop> {
  final _draft = CommentDraft();
  final _page = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    if (widget.focusComments) Future.delayed(const Duration(milliseconds: 350), () => _draft.focus.requestFocus());
  }

  @override
  void dispose() {
    _draft.dispose();
    _page.dispose();
    super.dispose();
  }

  /// Post voisin dans l'ordre du fil (`null` au bout de la liste).
  String? _neighbour(int step) {
    final ids = ref.read(feedPostIdsProvider).value?.ids ?? const <String>[];
    final i = ids.indexOf(widget.postId);
    if (i < 0 || i + step < 0 || i + step >= ids.length) return null;
    return ids[i + step];
  }

  /// Remplace la page par celle du voisin (même onglet, même préfixe).
  void _go(int step) {
    final next = _neighbour(step);
    if (next == null) return;
    final path = GoRouterState.of(context).uri.path;
    context.pushReplacement('${path.substring(0, path.lastIndexOf('/') + 1)}$next');
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(feedPostIdsProvider); // flèches à jour si le fil change
    final width = MediaQuery.sizeOf(context).width;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () => context.pop(),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _go(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _go(1),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: const Color(0xFF4A4A4A),
          body: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 40),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120, maxHeight: 860),
                    child: Material(
                      borderRadius: BorderRadius.circular(4),
                      clipBehavior: Clip.antiAlias,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _MediaPane(postId: widget.postId, page: _page)),
                          SizedBox(
                            width: width < 1264 ? 360 : 420,
                            child: PostDetailPanel(postId: widget.postId, draft: _draft),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  tooltip: context.l10n.commonClose,
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => context.pop(),
                ),
              ),
              if (_neighbour(-1) != null) _Arrow(left: true, tooltip: context.l10n.postPrevious, onTap: () => _go(-1)),
              if (_neighbour(1) != null) _Arrow(left: false, tooltip: context.l10n.postNext, onTap: () => _go(1)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Média sur fond noir, en entier (`contain`), points en bas, tap = plein écran.
class _MediaPane extends ConsumerWidget {
  const _MediaPane({required this.postId, required this.page});

  final String postId;
  final ValueNotifier<int> page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(postMediaProvider(postId).select((m) => m.items.length));
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PostMedia(
            postId: postId,
            page: page,
            fit: BoxFit.contain,
            heroTag: postHeroTag(postId),
            onTapMedia: (i) => openLightbox(context, postId, i),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: Center(
              child: ValueListenableBuilder(
                valueListenable: page,
                builder: (context, i, _) => CarouselDots(count: count, index: i),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.left, required this.tooltip, required this.onTap});

  final bool left;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left ? 12 : null,
      right: left ? null : 12,
      top: 0,
      bottom: 0,
      child: Center(
        child: IconButton.filled(
          tooltip: tooltip,
          style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
          icon: Icon(left ? Icons.chevron_left : Icons.chevron_right),
          onPressed: onTap,
        ),
      ),
    );
  }
}
