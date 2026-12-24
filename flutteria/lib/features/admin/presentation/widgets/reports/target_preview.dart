// Aperçu de la cible signalée, selon son type (maquette `targetPreview`).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/utils/time_ago.dart';
import '../../../../../core/widgets/app_avatar.dart';
import '../../../../../core/widgets/category_chip.dart';
import '../../../../../core/widgets/network_media.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';
import '../../providers/admin_providers.dart';
import '../admin_openers.dart';
import '../common/admin_format.dart';
import '../common/admin_ui.dart';
import '../posts/media_viewer.dart';
import 'report_target.dart';

class TargetPreview extends StatelessWidget {
  const TargetPreview({super.key, required this.target});
  final ReportTarget target;

  @override
  Widget build(BuildContext context) {
    final t = target;
    if (!t.exists) return _DeletedTarget(id: t.id);
    if (t.loading) return const Center(child: CircularProgressIndicator());
    return switch (t.type) {
      ReportTargetType.post => _PostPreview(post: t.post!),
      ReportTargetType.comment => _CommentPreview(comment: t.comment!),
      ReportTargetType.spot => _SpotPreview(spot: t.spot!),
      ReportTargetType.user => _UserPreview(user: t.user!),
    };
  }
}

class _DeletedTarget extends StatelessWidget {
  const _DeletedTarget({required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: colors.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.delete_outline, color: colors.like, size: 18),
              const SizedBox(width: 8),
              Text(context.l10n.adminRepDeletedTarget, style: TextStyle(fontWeight: FontWeight.w600, color: colors.like)),
            ],
          ),
          const SizedBox(height: 8),
          Text(id, style: TextStyle(color: colors.muted, fontSize: 14)),
        ],
      ),
    );
  }
}

/// Deux blocs côte à côte sur grand écran, l'un sous l'autre sinon.
class _Split extends StatelessWidget {
  const _Split({required this.left, required this.right});
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => c.maxWidth >= 640
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: left), const SizedBox(width: 16), Expanded(child: right)],
          )
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [left, const SizedBox(height: 16), right]),
  );
}

class _AuthorButton extends StatelessWidget {
  const _AuthorButton({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: () => openUserDrawer(context, user.uid),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppAvatar(url: user.avatarUrl, size: 32),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.displayName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            Row(
              children: [
                Text('@${user.handle} · ', style: TextStyle(fontSize: 12, color: context.colors.muted)),
                StatusBadge(user.status),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}

class _PostPreview extends ConsumerWidget {
  const _PostPreview({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final author = userOrUnknown(context, ref.watch(adminUsersByIdProvider), post.authorId);
    final spot = ref.watch(spotsByIdProvider)[post.spotId];
    return _Split(
      left: MediaViewer(post: post),
      right: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          _AuthorButton(user: author),
          if (spot != null)
            InkWell(
              onTap: () => openSpotEditor(context, spot.id),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.place, size: 16, color: context.primaryInk),
                  Text(spot.title, style: TextStyle(fontWeight: FontWeight.w600, color: context.primaryInk)),
                ],
              ),
            ),
          Text(post.caption, style: const TextStyle(fontSize: 14)),
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconCount(icon: Icons.favorite, count: post.likeCount),
              IconCount(icon: Icons.chat_bubble, count: post.commentCount),
              Text(adminDate(context, post.createdAt), style: TextStyle(color: colors.muted, fontSize: 14)),
            ],
          ),
          VisibilityBadge(hidden: post.hidden),
          AdminButton(label: l10n.adminActViewPost, icon: Icons.open_in_full, onPressed: () => openPostPreview(context, post.id)),
        ],
      ),
    );
  }
}

class _CommentPreview extends ConsumerWidget {
  const _CommentPreview({required this.comment});
  final Comment comment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final users = ref.watch(adminUsersByIdProvider);
    final author = userOrUnknown(context, users, comment.authorId);
    final post = ref.watch(adminPostsByIdProvider)[comment.postId];
    final spot = post == null ? null : ref.watch(spotsByIdProvider)[post.spotId];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAvatar(url: author.avatarUrl, size: 36, onTap: () => openUserDrawer(context, author.uid)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: '@${author.handle} ',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        children: [
                          TextSpan(text: timeAgo(l10n, comment.createdAt), style: TextStyle(fontWeight: FontWeight.w400, fontSize: 12, color: colors.muted)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(comment.text),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (post != null) ...[
          const SizedBox(height: 12),
          _RowLink(
            leading: PostThumb(post: post),
            overline: l10n.adminRepOnPost(users[post.authorId]?.handle ?? post.authorName, spot?.title ?? ''),
            title: post.caption,
            onTap: () => openPostPreview(context, post.id),
          ),
        ],
      ],
    );
  }
}

class _RowLink extends StatelessWidget {
  const _RowLink({required this.leading, required this.overline, required this.title, required this.onTap});
  final Widget leading;
  final String overline;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: colors.line)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(overline, style: TextStyle(fontSize: 12, color: colors.muted)),
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpotPreview extends ConsumerWidget {
  const _SpotPreview({required this.spot});
  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final creator = userOrUnknown(context, ref.watch(adminUsersByIdProvider), spot.authorId);
    final others = ref.watch(allSpotsProvider).value ?? const <Spot>[];
    final near = [
      for (final s in others)
        if (s.id != spot.id) (s, metersBetween(spot.location, s.location)),
    ].where((o) => o.$2 <= 1000).toList()
      ..sort((a, b) => a.$2.compareTo(b.$2));
    return _Split(
      left: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: colors.line)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NetworkMedia(url: spot.coverUrl, height: 160, fallbackIcon: categoryIcon(spot.category)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(spot.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  ToneChip(label: categoryLabel(l10n, spot.category), icon: categoryIcon(spot.category)),
                  Text(spot.address, style: TextStyle(color: colors.muted, fontSize: 14)),
                  Text('★ ${spot.ratingAverage.toStringAsFixed(1)} · ${l10n.adminPostsCount(spot.postCount)}', style: const TextStyle(fontSize: 14)),
                  Text(l10n.adminEditCreatedBy(creator.displayName, adminDate(context, spot.createdAt)), style: TextStyle(fontSize: 12, color: colors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
      right: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.adminRepNearby, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 8),
          if (near.isEmpty) Text(l10n.adminRepNoNearby, style: TextStyle(fontSize: 14, color: colors.muted)),
          for (final (s, m) in near.take(3))
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: NetworkMedia(url: s.coverUrl, width: 40, height: 40)),
              title: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              subtitle: Text(categoryLabel(l10n, s.category), style: const TextStyle(fontSize: 12)),
              trailing: Text(
                l10n.adminMergeDistance(m),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: m <= duplicateRadiusMeters ? colors.like : colors.muted),
              ),
              onTap: () => openSpotEditor(context, s.id),
            ),
        ],
      ),
    );
  }
}

class _UserPreview extends ConsumerWidget {
  const _UserPreview({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        children: [
          AppAvatar(url: user.avatarUrl, size: 64),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 200, maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(user.displayName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Text('@${user.handle}', style: TextStyle(fontSize: 14, color: colors.muted)),
                Wrap(spacing: 4, children: [RoleBadge(user.role), StatusBadge(user.status)]),
                if (user.bio.isNotEmpty) Text(user.bio, style: const TextStyle(fontSize: 14)),
                Text(
                  '${l10n.adminUserJoined(adminDate(context, user.createdAt))} · ${l10n.adminPostsCount(user.postCount)}',
                  style: TextStyle(fontSize: 12, color: colors.muted),
                ),
              ],
            ),
          ),
          AdminButton(label: l10n.adminActOpenUser, icon: Icons.account_circle_outlined, onPressed: () => openUserDrawer(context, user.uid)),
        ],
      ),
    );
  }
}
