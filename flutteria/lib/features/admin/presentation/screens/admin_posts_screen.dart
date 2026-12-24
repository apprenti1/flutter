import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/admin_rules.dart';
import '../providers/admin_filters.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_openers.dart';
import '../widgets/common/admin_fields.dart';
import '../widgets/common/admin_format.dart';
import '../widgets/common/admin_table.dart';
import '../widgets/common/admin_ui.dart';
import '../widgets/common/moderation_flows.dart';
import '../widgets/posts/media_viewer.dart';

/// Posts (BO-08) : tous les posts, masqués compris ; filtres visibilité et
/// photo / vidéo ; masquer / réafficher ; aperçu avec lecture des médias.
class AdminPostsScreen extends ConsumerWidget {
  const AdminPostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final posts = ref.watch(adminPostsProvider);
    final list = posts.value ?? const <Post>[];
    return AdminPage(
      children: [
        AdminPageHeader(title: l10n.adminPostsTitle, subtitle: l10n.adminPostsSubtitle(list.length, list.where((p) => p.hidden).length)),
        const _PostsToolbar(),
        const SizedBox(height: 16),
        posts.when(
          loading: () => const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator())),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(adminPostsProvider)),
          data: (all) => _PostsTable(posts: all),
        ),
      ],
    );
  }
}

class _PostsToolbar extends ConsumerWidget {
  const _PostsToolbar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(tableQueryProvider('posts'));
    final notifier = ref.read(tableQueryProvider('posts').notifier);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AdminSearchField(hint: l10n.adminPostsSearch, value: query.q, onChanged: notifier.setQuery),
        AdminSegmented<String>(
          items: [SegmentItem('all', l10n.adminVisAll), SegmentItem('visible', l10n.adminVisVisible), SegmentItem('hidden', l10n.adminVisHidden)],
          value: query.filter('vis'),
          onChanged: (v) => notifier.setFilter('vis', v),
        ),
        AdminSegmented<String>(
          items: [
            SegmentItem('all', l10n.adminMediaAll),
            SegmentItem('photo', l10n.adminMediaPhoto, icon: Icons.image_outlined),
            SegmentItem('video', l10n.adminMediaVideo, icon: Icons.videocam_outlined),
          ],
          value: query.filter('media'),
          onChanged: (v) => notifier.setFilter('media', v),
        ),
      ],
    );
  }
}

Comparable<Object?> postSortKey(String key, Post p, Map<String, Spot> spots, Map<String, AppUser> users) => switch (key) {
  'caption' => p.caption,
  'spot' => spots[p.spotId]?.title ?? '',
  'author' => users[p.authorId]?.handle ?? p.authorName,
  'likes' => p.likeCount,
  'comments' => p.commentCount,
  'visibility' => p.hidden ? 1 : 0,
  _ => p.createdAt ?? DateTime(0),
} as Comparable<Object?>;

class _PostsTable extends ConsumerWidget {
  const _PostsTable({required this.posts});
  final List<Post> posts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(tableQueryProvider('posts'));
    final notifier = ref.read(tableQueryProvider('posts').notifier);
    final spots = ref.watch(spotsByIdProvider);
    final users = ref.watch(adminUsersByIdProvider);
    final vis = query.filter('vis'), media = query.filter('media');
    final filtered = posts.where(
      (p) => (vis == 'all' || (vis == 'hidden') == p.hidden) &&
          (media == 'all' || (media == 'video') == p.hasVideo) &&
          matchesQuery(query.q, [p.caption, spots[p.spotId]?.title ?? '', users[p.authorId]?.handle ?? '', users[p.authorId]?.displayName ?? '']),
    );
    if (filtered.isEmpty) return AdminFilteredEmpty(onReset: notifier.reset);
    final sorted = sortedBy(filtered, (p) => postSortKey(query.sortKey, p, spots, users), ascending: query.ascending);
    final slice = paginate(sorted, query.page);
    return AdminTable(
      columns: [
        AdminColumn(l10n.adminColMedia, width: 72),
        AdminColumn(l10n.adminColCaption, flex: 3, sortKey: 'caption'),
        AdminColumn(l10n.adminColSpot, flex: 2, sortKey: 'spot'),
        AdminColumn(l10n.adminColAuthor, flex: 2, sortKey: 'author'),
        AdminColumn(l10n.adminColLikes, width: 80, sortKey: 'likes', numeric: true, end: true),
        AdminColumn(l10n.adminColComments, width: 110, sortKey: 'comments', numeric: true, end: true),
        AdminColumn(l10n.adminColDate, width: 120, sortKey: 'date', numeric: true),
        AdminColumn(l10n.adminColVisibility, width: 120, sortKey: 'visibility', numeric: true),
        AdminColumn(l10n.adminColActions, width: 140, end: true),
      ],
      rows: [for (final p in slice.rows) _row(context, ref, p, spots[p.spotId], userOrUnknown(context, users, p.authorId))],
      sortKey: query.sortKey,
      ascending: query.ascending,
      onSort: (k, numeric) => notifier.sortBy(k, numeric: numeric),
      slice: slice,
      onPage: notifier.setPage,
      minWidth: 1080,
    );
  }

  AdminRow _row(BuildContext context, WidgetRef ref, Post p, Spot? spot, AppUser author) {
    final l10n = context.l10n;
    return AdminRow(
      dimmed: p.hidden,
      onTap: () => openPostPreview(context, p.id),
      cells: [
        PostThumb(post: p),
        _CaptionCell(post: p),
        spot == null
            ? const Text('—')
            : InkWell(
                onTap: () => openSpotEditor(context, spot.id),
                child: Text(spot.title, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w500, color: context.primaryInk)),
              ),
        InkWell(
          onTap: () => openUserDrawer(context, author.uid),
          child: Row(
            children: [
              AppAvatar(url: author.avatarUrl, size: 24),
              const SizedBox(width: 8),
              Flexible(child: Text('@${author.handle}', overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
        Text('${p.likeCount}'),
        Text('${p.commentCount}'),
        Text(adminDate(context, p.createdAt)),
        VisibilityBadge(hidden: p.hidden),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AdminIconButton(icon: Icons.open_in_full, tooltip: l10n.adminActPreview, onPressed: () => openPostPreview(context, p.id)),
            AdminIconButton(
              icon: p.hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              tooltip: p.hidden ? l10n.adminActShowPost : l10n.adminActHidePost,
              onPressed: () => togglePostHidden(context, ref, p),
            ),
            AdminIconButton(icon: Icons.place_outlined, tooltip: l10n.adminActOpenSpot, onPressed: () => openSpotEditor(context, p.spotId)),
          ],
        ),
      ],
    );
  }
}

class _CaptionCell extends ConsumerWidget {
  const _CaptionCell({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(reportGroupsProvider).value ?? const <ReportGroup>[];
    final open = groups.where((g) => g.key == groupKey(ReportTargetType.post, post.id)).firstOrNull?.openCount ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(post.caption, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w500, color: post.hidden ? context.colors.muted : null)),
        if (open > 0) ...[const SizedBox(height: 2), ToneChip(label: context.l10n.adminRepOpenCount(open), tone: Tone.danger, icon: Icons.flag)],
      ],
    );
  }
}
