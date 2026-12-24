import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/adaptive_sheet.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/utils/share_links.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/interaction_providers.dart';
import '../providers/post_providers.dart';
import 'caption_dialog.dart';
import 'guarded_action.dart';
import 'report_sheet.dart';
import 'share_sheet.dart';

/// Menu « … » d'un post (maquettes `openPostMenu`). [onDetail] : déjà sur la
/// page du post (pas de ligne « Ouvrir le post »). Les actions utilisent le
/// [context] de l'écran, toujours valide une fois la feuille fermée.
Future<void> openPostMenu(BuildContext context, String postId, {bool onDetail = false}) =>
    showAdaptiveSheet<void>(context, builder: (_) => PostMenuSheet(postId: postId, host: context, onDetail: onDetail));

class PostMenuSheet extends ConsumerWidget {
  const PostMenuSheet({super.key, required this.postId, required this.host, this.onDetail = false});

  final String postId;
  final BuildContext host;
  final bool onDetail;

  Future<void> _delete(PostActions actions) async {
    final l10n = host.l10n;
    final ok = await showConfirmDialog(host, title: l10n.postDeleteTitle, body: l10n.postDeleteBody, confirmLabel: l10n.commonDelete, destructive: true);
    if (!ok || !host.mounted) return;
    final done = await guarded(host, () async {
      await actions.deletePost(postId);
      return true;
    });
    if (done != true || !host.mounted) return;
    showInfoSnackBar(host, l10n.postDeleted);
    if (onDetail) host.pop();
  }

  Future<void> _copy() async {
    final l10n = host.l10n;
    await Clipboard.setData(ClipboardData(text: postShareUrl(postId)));
    if (host.mounted) showInfoSnackBar(host, l10n.feedLinkCopied);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final post = ref.watch(postByIdProvider(postId));
    final me = ref.watch(currentUserProvider).value;
    if (post == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final author = ref.watch(authorOfPostProvider(postId));
    final spotTitle = ref.watch(spotsByIdProvider.select((m) => m[post.spotId]?.title)) ?? '';
    final saved = ref.watch(favoriteViewProvider(post.spotId));
    final mine = me?.uid == post.authorId;
    // Lu maintenant : le `ref` de la feuille n'est plus utilisable après sa fermeture.
    final actions = ref.read(postActionsProvider);
    // Ferme la feuille puis lance l'action sur l'écran d'origine.
    VoidCallback run(void Function() action) => () {
      Navigator.of(context).pop();
      action();
    };
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text('${author?.label ?? ''} · $spotTitle', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.colors.muted, fontSize: 13)),
        ),
        if (!onDetail) _Row(icon: Icons.open_in_full, label: l10n.postMenuOpenPost, onTap: run(() => host.openPost(postId))),
        _Row(icon: Icons.location_on_outlined, label: l10n.postMenuSeeSpot, onTap: run(() => host.openSpot(post.spotId))),
        _Row(
          icon: saved ? Icons.bookmark : Icons.bookmark_border,
          label: saved ? l10n.feedUnsaveSpot : l10n.feedSaveSpot,
          onTap: run(() => guarded(host, () => actions.toggleFavorite(post.spotId))),
        ),
        if (author != null && !mine)
          _Row(icon: Icons.person_outline, label: l10n.postMenuProfile(author.label), onTap: run(() => host.openUser(author.uid))),
        _Row(icon: Icons.send_outlined, label: l10n.postMenuShare, onTap: run(() => openShareSheet(host, postId: postId))),
        _Row(icon: Icons.link, label: l10n.shareCopyLink, onTap: run(_copy)),
        _Row(icon: Icons.map_outlined, label: l10n.postMenuShowOnMap, onTap: run(() => host.go(Uri(path: Routes.map, queryParameters: {'spot': post.spotId}).toString()))),
        if (mine) _Row(icon: Icons.edit_outlined, label: l10n.postMenuEditCaption, onTap: run(() => editCaption(host, actions, post))),
        if (!mine)
          _Row(
            icon: Icons.flag_outlined,
            label: l10n.postMenuReport,
            danger: true,
            onTap: run(() => openReportSheet(host, type: ReportTargetType.post, targetId: postId)),
          ),
        if (mine || (me?.isModerator ?? false))
          _Row(icon: Icons.delete_outline, label: l10n.postMenuDelete, danger: true, onTap: run(() => _delete(actions))),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.onTap, this.danger = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? context.colors.like : context.colors.fg;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: TextStyle(color: color, fontWeight: danger ? FontWeight.w600 : null)),
      onTap: onTap,
    );
  }
}
