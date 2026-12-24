import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/category_chip.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/network_media.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/admin_rules.dart';
import '../providers/admin_actions.dart';
import '../providers/admin_filters.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_openers.dart';
import '../widgets/common/admin_feedback.dart';
import '../widgets/common/admin_fields.dart';
import '../widgets/common/admin_format.dart';
import '../widgets/common/admin_table.dart';
import '../widgets/common/admin_ui.dart';

/// Spots (BO-07) : table triable, recherche, filtre par catégorie ;
/// clic → fiche d'édition ; fusion et suppression par ligne.
class AdminSpotsScreen extends ConsumerWidget {
  const AdminSpotsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spots = ref.watch(allSpotsProvider);
    return AdminPage(
      children: [
        AdminPageHeader(title: l10n.adminSpotsTitle, subtitle: l10n.adminSpotsSubtitle(spots.value?.length ?? 0)),
        const _SpotsToolbar(),
        const SizedBox(height: 16),
        spots.when(
          loading: () => const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator())),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(allSpotsIncludingMergedProvider)),
          data: (list) => _SpotsTable(spots: list),
        ),
      ],
    );
  }
}

class _SpotsToolbar extends ConsumerWidget {
  const _SpotsToolbar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(tableQueryProvider('spots'));
    final notifier = ref.read(tableQueryProvider('spots').notifier);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        AdminSearchField(hint: l10n.adminSpotsSearch, value: query.q, onChanged: notifier.setQuery),
        AdminDropdown<String>(
          value: query.filter('cat'),
          label: l10n.adminColCategory,
          items: [('all', l10n.adminCatAll), for (final c in Category.values) (c.wire, categoryLabel(l10n, c))],
          onChanged: (v) => notifier.setFilter('cat', v),
        ),
      ],
    );
  }
}

/// Valeur de tri de chaque colonne.
Comparable<Object?> spotSortKey(String key, Spot s, AppLocalizations l10n, Map<String, AppUser> users) => switch (key) {
  'name' => s.title,
  'category' => categoryLabel(l10n, s.category),
  'posts' => s.postCount,
  'rating' => s.ratingAverage,
  'creator' => users[s.authorId]?.displayName ?? s.authorName,
  _ => s.createdAt ?? DateTime(0),
} as Comparable<Object?>;

class _SpotsTable extends ConsumerWidget {
  const _SpotsTable({required this.spots});
  final List<Spot> spots;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(tableQueryProvider('spots'));
    final notifier = ref.read(tableQueryProvider('spots').notifier);
    final users = ref.watch(adminUsersByIdProvider);
    final cat = query.filter('cat');
    final filtered = spots.where(
      (s) => (cat == 'all' || s.category.wire == cat) &&
          matchesQuery(query.q, [s.title, s.address, ...s.tags, users[s.authorId]?.handle ?? '']),
    );
    if (filtered.isEmpty) return AdminFilteredEmpty(onReset: notifier.reset);
    final sorted = sortedBy(filtered, (s) => spotSortKey(query.sortKey, s, l10n, users), ascending: query.ascending);
    final slice = paginate(sorted, query.page);
    return AdminTable(
      columns: [
        AdminColumn(l10n.adminColCover, width: 72),
        AdminColumn(l10n.adminColName, flex: 3, sortKey: 'name'),
        AdminColumn(l10n.adminColCategory, flex: 2, sortKey: 'category'),
        AdminColumn(l10n.adminColPosts, width: 90, sortKey: 'posts', numeric: true, end: true),
        AdminColumn(l10n.adminColRating, width: 110, sortKey: 'rating', numeric: true),
        AdminColumn(l10n.adminColCreator, flex: 2, sortKey: 'creator'),
        AdminColumn(l10n.adminColCreated, width: 130, sortKey: 'created', numeric: true),
        AdminColumn(l10n.adminColActions, width: 140, end: true),
      ],
      rows: [for (final s in slice.rows) _row(context, ref, s, users)],
      sortKey: query.sortKey,
      ascending: query.ascending,
      onSort: (k, numeric) => notifier.sortBy(k, numeric: numeric),
      slice: slice,
      onPage: notifier.setPage,
    );
  }

  AdminRow _row(BuildContext context, WidgetRef ref, Spot s, Map<String, AppUser> users) {
    final l10n = context.l10n;
    final creator = userOrUnknown(context, users, s.authorId);
    return AdminRow(
      onTap: () => openSpotEditor(context, s.id),
      cells: [
        ClipRRect(borderRadius: BorderRadius.circular(8), child: NetworkMedia(url: s.coverUrl, width: 44, height: 44, fallbackIcon: categoryIcon(s.category))),
        _NameCell(spot: s),
        ToneChip(label: categoryLabel(l10n, s.category), icon: categoryIcon(s.category)),
        Text('${s.postCount}', style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(s.ratingCount == 0 ? '—' : '★ ${s.ratingAverage.toStringAsFixed(1)} (${s.ratingCount})'),
        Row(
          children: [
            AppAvatar(url: creator.avatarUrl, size: 24),
            const SizedBox(width: 8),
            Flexible(child: Text('@${creator.handle}', overflow: TextOverflow.ellipsis)),
          ],
        ),
        Text(adminDate(context, s.createdAt)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AdminIconButton(icon: Icons.edit_outlined, tooltip: l10n.commonEdit, onPressed: () => openSpotEditor(context, s.id)),
            AdminIconButton(icon: Icons.merge, tooltip: l10n.adminActMerge, onPressed: () => openMergeDialog(context, s.id)),
            AdminIconButton(icon: Icons.delete_outline, tooltip: l10n.commonDelete, danger: true, onPressed: () => deleteSpotFlow(context, ref, s)),
          ],
        ),
      ],
    );
  }
}

class _NameCell extends ConsumerWidget {
  const _NameCell({required this.spot});
  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(reportGroupsProvider).value ?? const <ReportGroup>[];
    final open = groups.where((g) => g.key == groupKey(ReportTargetType.spot, spot.id)).firstOrNull?.openCount ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(child: Text(spot.title, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
            if (open > 0) ...[const SizedBox(width: 6), ToneChip(label: '$open', tone: Tone.danger, icon: Icons.flag)],
          ],
        ),
        Text(spot.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: context.colors.muted)),
      ],
    );
  }
}

/// Suppression d'un spot depuis la table (case « je comprends » obligatoire).
Future<void> deleteSpotFlow(BuildContext context, WidgetRef ref, Spot spot) async {
  final l10n = context.l10n;
  final ok = await showAdminConfirm(
    context,
    title: l10n.adminDelTitle(spot.title),
    body: l10n.adminDelBody(spot.postCount),
    icon: Icons.delete_outline,
    destructive: true,
    confirmLabel: l10n.commonDelete,
    ack: l10n.adminDelAck,
  );
  if (ok == null || !context.mounted) return;
  await runAdminAction(
    context,
    () => ref.read(adminActionsProvider).deleteSpot(spot.id),
    success: () => l10n.adminDelDone(spot.title),
    icon: Icons.delete_outline,
  );
}
