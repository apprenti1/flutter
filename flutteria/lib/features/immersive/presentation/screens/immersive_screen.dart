import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/router/tab_events.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/video_auto_player.dart';
import '../../../../data/providers.dart';
import '../../../feed/presentation/providers/feed_providers.dart';
import '../widgets/reel_page.dart';

/// Onglet Immersif (FEED-09) : `PageView` vertical plein écran, un post par
/// page, vidéos lues automatiquement sans le son (MEDIA-09). Les vidéos se
/// mettent en pause quand on quitte l'onglet (`VideoAutoPlayer` écoute
/// `tabEventProvider`). Desktop : ↑ ↓ pour naviguer.
class ImmersiveScreen extends ConsumerStatefulWidget {
  const ImmersiveScreen({super.key});

  @override
  ConsumerState<ImmersiveScreen> createState() => _ImmersiveScreenState();
}

class _ImmersiveScreenState extends ConsumerState<ImmersiveScreen> {
  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _step(int direction) => direction > 0
      ? _pages.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic)
      : _pages.previousPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);

  @override
  Widget build(BuildContext context) {
    // Toucher l'onglet Immersif déjà actif revient au premier post.
    ref.listen(tabEventProvider, (_, e) {
      if (e?.tab == AppTab.immersive && e?.kind == TabEventKind.reselected && _pages.hasClients) {
        _pages.animateToPage(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
      }
    });
    final desktop = context.isDesktop;
    final ids = ref.watch(immersivePostIdsProvider);
    final body = ids.when(
      loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
      error: (error, _) => ErrorView(error: error, onRetry: () => ref.invalidate(postsFeedProvider)),
      data: (list) => list.ids.isEmpty
          ? EmptyState(icon: Icons.movie_outlined, message: context.l10n.immersiveEmpty)
          : PageView.builder(
              controller: _pages,
              scrollDirection: Axis.vertical,
              itemCount: list.ids.length,
              itemBuilder: (context, i) => desktop
                  ? ReelPageDesktop(key: ValueKey(list.ids[i]), postId: list.ids[i])
                  : ReelPage(key: ValueKey(list.ids[i]), postId: list.ids[i]),
            ),
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _step(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _step(-1),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: desktop ? context.colors.bg : Colors.black,
          body: Stack(
            fit: StackFit.expand,
            children: [
              body,
              if (!desktop) const _TopBar(),
              if (desktop) _DesktopArrows(onStep: _step),
            ],
          ),
        ),
      ),
    );
  }
}

/// « Immersif » · son des vidéos · créer un post (maquette).
class _TopBar extends ConsumerWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = ref.watch(videoMutedProvider);
    final l10n = context.l10n;
    const shadow = [Shadow(blurRadius: 6, color: Colors.black54)];
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              const SizedBox(width: 16),
              Text(l10n.navImmersive, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700, shadows: shadow)),
              const Spacer(),
              IconButton(
                tooltip: l10n.immersiveSound,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(muted ? Icons.volume_off_outlined : Icons.volume_up_outlined, key: ValueKey(muted), color: Colors.white, shadows: shadow),
                ),
                onPressed: ref.read(videoMutedProvider.notifier).toggle,
              ),
              IconButton(
                tooltip: l10n.immersiveCreate,
                icon: const Icon(Icons.photo_camera_outlined, color: Colors.white, shadows: shadow),
                onPressed: () => context.openCreate(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopArrows extends StatelessWidget {
  const _DesktopArrows({required this.onStep});

  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = IconButton.styleFrom(backgroundColor: context.colors.surface2, foregroundColor: context.colors.fg);
    return Positioned(
      right: 20,
      top: 0,
      bottom: 0,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton.filled(style: style, tooltip: l10n.postPrevious, icon: const Icon(Icons.keyboard_arrow_up), onPressed: () => onStep(-1)),
          const SizedBox(height: 12),
          IconButton.filled(style: style, tooltip: l10n.postNext, icon: const Icon(Icons.keyboard_arrow_down), onPressed: () => onStep(1)),
        ],
      ),
    );
  }
}
