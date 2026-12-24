// Aperçu d'un post (BO-08) : médias, légende, compteurs, respect des règles
// de médias, commentaires (suppression), masquer / réafficher.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/utils/time_ago.dart';
import '../../../../../core/widgets/app_avatar.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../../../domain/usecases/usecases.dart';
import '../../../domain/admin_rules.dart';
import '../../providers/admin_providers.dart';
import '../admin_openers.dart';
import '../common/admin_feedback.dart';
import '../common/admin_format.dart';
import '../common/admin_ui.dart';
import '../common/moderation_flows.dart';
import 'media_viewer.dart';

class PostPreviewDialog extends ConsumerWidget {
  const PostPreviewDialog({super.key, required this.postId});
  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final post = ref.watch(adminPostsByIdProvider)[postId];
    final size = MediaQuery.sizeOf(context);
    final users = ref.watch(adminUsersByIdProvider);
    final spot = post == null ? null : ref.watch(spotsByIdProvider)[post.spotId];
    return Dialog(
      backgroundColor: context.colors.bg,
      insetPadding: EdgeInsets.all(size.width < 600 ? 8 : 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1024),
        child: post == null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AdminLayerHeader(title: l10n.adminActPreview, icon: Icons.image_outlined),
                  AdminEmpty(icon: Icons.delete_outline, title: l10n.adminRepDeletedTarget),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminLayerHeader(
                    title: l10n.adminPreviewTitle(users[post.authorId]?.handle ?? post.authorName),
                    subtitle: '${spot?.title ?? post.spotId} · ${adminDateTime(context, post.createdAt)}',
                    icon: Icons.image_outlined,
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: LayoutBuilder(
                        builder: (context, c) {
                          final viewer = MediaViewer(post: post, height: (size.height * 0.6).clamp(280, 600).toDouble());
                          final side = _PostSide(post: post);
                          return c.maxWidth >= 720
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [Expanded(flex: 6, child: viewer), const SizedBox(width: 20), Expanded(flex: 5, child: side)],
                                )
                              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [viewer, const SizedBox(height: 20), side]);
                        },
                      ),
                    ),
                  ),
                  _PreviewFooter(post: post, spot: spot),
                ],
              ),
      ),
    );
  }
}

class _PostSide extends ConsumerWidget {
  const _PostSide({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final author = userOrUnknown(context, ref.watch(adminUsersByIdProvider), post.authorId);
    final spot = ref.watch(spotsByIdProvider)[post.spotId];
    final groups = ref.watch(reportGroupsProvider).value ?? const <ReportGroup>[];
    final open = groups.where((g) => g.key == groupKey(ReportTargetType.post, post.id)).firstOrNull?.openCount ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        InkWell(
          onTap: () => openUserDrawer(context, author.uid),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppAvatar(url: author.avatarUrl, size: 36),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(author.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('@${author.handle}', style: TextStyle(fontSize: 12, color: colors.muted)),
                ],
              ),
            ],
          ),
        ),
        if (spot != null)
          InkWell(
            onTap: () => openSpotEditor(context, spot.id),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.place, size: 16, color: context.primaryInk),
                const SizedBox(width: 4),
                Text(spot.title, style: TextStyle(fontWeight: FontWeight.w600, color: context.primaryInk)),
              ],
            ),
          ),
        Text(post.caption, style: const TextStyle(fontSize: 14)),
        Wrap(
          spacing: 16,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconCount(icon: Icons.favorite, count: post.likeCount),
            IconCount(icon: Icons.chat_bubble, count: post.commentCount),
            Text(timeAgo(l10n, post.createdAt), style: TextStyle(fontSize: 14, color: colors.muted)),
          ],
        ),
        Wrap(
          spacing: 4,
          children: [
            VisibilityBadge(hidden: post.hidden),
            if (open > 0) ToneChip(label: l10n.adminRepOpenCount(open), tone: Tone.danger, icon: Icons.flag),
          ],
        ),
        _RulesCheck(post: post),
        _Comments(postId: post.id),
      ],
    );
  }
}

class _Comments extends ConsumerWidget {
  const _Comments({required this.postId});
  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final comments = ref.watch(adminCommentsProvider(postId));
    final users = ref.watch(adminUsersByIdProvider);
    final list = comments.value ?? const <Comment>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.adminPreviewComments(list.length), style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (comments.isLoading && !comments.hasValue) const Center(child: CircularProgressIndicator()),
        if (comments.hasError) Text(l10n.adminPreviewNoComments, style: TextStyle(color: colors.muted)),
        if (comments.hasValue && list.isEmpty) Text(l10n.adminPreviewNoComments, style: TextStyle(color: colors.muted)),
        for (final c in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppAvatar(url: users[c.authorId]?.avatarUrl ?? c.authorAvatarUrl, size: 26),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(TextSpan(
                          text: '@${users[c.authorId]?.handle ?? c.authorName} ',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          children: [TextSpan(text: timeAgo(l10n, c.createdAt), style: TextStyle(fontWeight: FontWeight.w400, color: colors.muted))],
                        )),
                        Text(c.text, style: const TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                ),
                AdminIconButton(icon: Icons.delete_outline, tooltip: l10n.adminActDeleteComment, danger: true, onPressed: () => deleteCommentFlow(context, ref, c)),
              ],
            ),
          ),
      ],
    );
  }
}

class _PreviewFooter extends ConsumerWidget {
  const _PreviewFooter({required this.post, required this.spot});
  final Post post;
  final Spot? spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(color: colors.surface, border: Border(top: BorderSide(color: colors.line))),
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: 8,
        runSpacing: 8,
        children: [
          if (spot != null) AdminButton(label: l10n.adminActOpenSpot, icon: Icons.place_outlined, onPressed: () => openSpotEditor(context, spot!.id)),
          post.hidden
              ? AdminButton(label: l10n.adminActShowPost, icon: Icons.visibility_outlined, kind: AdminButtonKind.primary, onPressed: () => togglePostHidden(context, ref, post))
              : AdminButton(label: l10n.adminActHidePost, icon: Icons.visibility_off_outlined, kind: AdminButtonKind.danger, onPressed: () => togglePostHidden(context, ref, post)),
          AdminButton(label: l10n.commonClose, onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}

/// Le post respecte-t-il les règles de médias (nombre, durée des vidéos) ?
class _RulesCheck extends StatelessWidget {
  const _RulesCheck({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final longest = post.media.where((m) => m.isVideo).fold<double>(0, (a, m) => (m.durationSec ?? 0) > a ? m.durationSec! : a);
    final rulesOk = post.media.length <= MediaRules.maxItems && longest <= MediaRules.maxVideoSeconds;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: rulesOk ? colors.surface : colors.star.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(rulesOk ? Icons.check_circle_outline : Icons.warning_amber_rounded, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              rulesOk
                  ? l10n.adminPreviewRulesOk(post.media.length, MediaRules.maxItems, MediaRules.maxVideoSeconds)
                  : l10n.adminPreviewRulesKo(post.media.length, MediaRules.maxItems, MediaRules.maxVideoSeconds),
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
