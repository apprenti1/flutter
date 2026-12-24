import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/post_providers.dart';
import '../widgets/post_navigation.dart';
import 'post_detail_desktop.dart';
import 'post_detail_mobile.dart';

/// Page d'un post `/post/:postId` (DET-09) : mise en page mobile (carte +
/// commentaires) ou desktop (média à gauche, infos à droite, précédent/suivant).
/// Post supprimé, ou masqué pour un autre que l'auteur ou un modérateur →
/// « Publication indisponible » (SHARE-08).
class PostDetailScreen extends ConsumerWidget {
  const PostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final post = ref.watch(livePostProvider(postId));
    final focusComments = GoRouterState.of(context).uri.queryParameters['focus'] == focusCommentsQuery;
    return post.when(
      loading: () => const _Frame(child: Center(child: CircularProgressIndicator())),
      error: (error, _) => _Frame(child: ErrorView(error: error, onRetry: () => ref.invalidate(postProvider(postId)))),
      data: (post) {
        if (post == null || !_canSee(ref, post)) {
          return _Frame(child: EmptyState(icon: Icons.visibility_off_outlined, message: context.l10n.postUnavailable));
        }
        return context.isDesktop
            ? PostDetailDesktop(postId: postId, focusComments: focusComments)
            : PostDetailMobile(postId: postId, focusComments: focusComments);
      },
    );
  }

  /// Post masqué : visible par son auteur et les modérateurs seulement (POST-12).
  bool _canSee(WidgetRef ref, Post post) {
    if (!post.hidden) return true;
    final me = ref.watch(currentUserProvider).value;
    return me != null && (me.uid == post.authorId || me.isModerator);
  }
}

/// Cadre minimal (barre avec retour) pour le chargement et les erreurs.
class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.postTitle), backgroundColor: context.colors.bg),
      body: child,
    );
  }
}
