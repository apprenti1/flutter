import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../data/create_post_sync.dart';
import '../create_actions.dart';
import '../providers/create_providers.dart';
import '../widgets/create_header.dart';
import '../widgets/media_preview.dart';
import '../widgets/step_annotate.dart';
import '../widgets/step_caption.dart';
import '../widgets/step_media.dart';
import '../widgets/step_spot.dart';

/// Assistant de création en 4 étapes (`/create`, `/create?spotId=…`), plein écran :
/// 1. Médias, 2. Annoter, 3. Choisir le spot, 4. Légende + Publier.
/// [initialSpotId] : spot présélectionné par « Publier ici » (POST-18).
class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key, this.initialSpotId});

  final String? initialSpotId;

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  @override
  void initState() {
    super.initState();
    final spotId = widget.initialSpotId;
    // Un provider ne se modifie pas pendant la construction : on attend la fin du frame.
    if (spotId != null) {
      scheduleMicrotask(() {
        if (mounted) ref.read(createPostProvider.notifier).preselectSpot(spotId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Enregistre le handler `create_post` de la file d'envoi.
    ref.watch(createPostSyncProvider);
    return PopScope(
      canPop: false,
      // Retour système (Android) = même effet que la croix / la flèche.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) closeOrBack(context, ref);
      },
      child: Scaffold(
        backgroundColor: context.isDesktop ? context.colors.surface2 : context.colors.bg,
        body: SafeArea(child: context.isDesktop ? const _DesktopLayout() : const _MobileLayout()),
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  const _MobileLayout();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      CreateHeader(),
      StepProgress(),
      Expanded(child: _StepSwitcher(wide: false)),
    ],
  );
}

/// Desktop / tablette : panneau centré (plus large aux étapes 3 et 4, avec
/// l'aperçu du média à gauche), comme la fenêtre de création de la maquette.
class _DesktopLayout extends ConsumerWidget {
  const _DesktopLayout();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(createPostProvider.select((s) => s.step));
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        constraints: BoxConstraints(maxWidth: step >= 3 ? 1100 : 820, maxHeight: 820),
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.colors.bg,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8))],
        ),
        clipBehavior: Clip.antiAlias,
        child: const Column(
          children: [
            CreateHeader(),
            StepProgress(),
            Expanded(child: _StepSwitcher(wide: true)),
          ],
        ),
      ),
    );
  }
}

/// Corps de l'étape courante. AnimatedSwitcher : fondu + glissement à chaque
/// changement d'étape.
class _StepSwitcher extends ConsumerWidget {
  const _StepSwitcher({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(createPostProvider.select((s) => s.step));
    final Widget body = switch (step) {
      1 => const StepMedia(),
      2 => const StepAnnotate(),
      3 => const StepSpot(),
      _ => const StepCaption(),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeOut,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(begin: const Offset(0.04, 0), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(
        key: ValueKey(step),
        // Desktop, étapes 3 et 4 : aperçu du premier média à gauche.
        child: wide && step >= 3
            ? Row(
                children: [
                  Expanded(
                    child: ColoredBox(color: context.colors.surface2, child: const FirstMediaPreview()),
                  ),
                  SizedBox(width: 440, child: body),
                ],
              )
            : body,
      ),
    );
  }
}
