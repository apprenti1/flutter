// Cartes du tableau de bord : activité 14 jours, « À traiter », donut des
// catégories, top des spots, dernières actions.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/router/routes.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/widgets/category_chip.dart';
import '../../../../../core/widgets/error_view.dart';
import '../../../../../core/widgets/network_media.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';
import '../../providers/admin_filters.dart';
import '../../providers/admin_providers.dart';
import '../admin_openers.dart';
import '../audit/audit_row.dart';
import '../common/admin_format.dart';
import '../common/admin_ui.dart';
import 'activity_chart.dart';
import 'category_donut.dart';

/// Graphique d'activité : posts et nouveaux utilisateurs par jour
/// (`/admin/stats`), recalculés depuis Firestore si l'API ne répond pas.
class ActivityCard extends ConsumerWidget {
  const ActivityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stats = ref.watch(adminStatsProvider).value;
    final posts = ref.watch(adminPostsProvider);
    final users = ref.watch(allUsersProvider).value ?? const <AppUser>[]; // repli sans l'API
    final hidden = ref.watch(chartHiddenSeriesProvider);
    final now = ref.watch(adminClockProvider)();
    final fromApi = stats != null && stats.activity14d.length > 1;
    // Les 14 jours : ceux de l'API, sinon les 14 derniers jours locaux.
    final days = fromApi
        ? [for (final d in stats.activity14d) DateTime(d.day.year, d.day.month, d.day.day)]
        : [for (var i = 13; i >= 0; i--) DateTime(now.year, now.month, now.day - i)];
    final series = ChartSeries(
      days: days,
      // Sans l'API, posts comptés dans le flux temps réel.
      posts: fromApi
          ? [for (final d in stats.activity14d) d.count]
          : countPerDay((posts.value ?? const <Post>[]).map((p) => p.createdAt), days),
      users: fromApi
          ? [for (final d in stats.activity14d) d.users]
          : countPerDay(users.map((u) => u.createdAt), days),
    );
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [AdminSectionTitle(l10n.adminChartTitle, bottom: 0), _Legend(series: series, hidden: hidden)],
          ),
          const SizedBox(height: 12),
          if (!fromApi && posts.isLoading)
            const SizedBox(height: 260, child: Center(child: CircularProgressIndicator()))
          else
            ActivityChart(series: series, showPosts: !hidden.contains('posts'), showUsers: !hidden.contains('users')),
        ],
      ),
    );
  }
}

class _Legend extends ConsumerWidget {
  const _Legend({required this.series, required this.hidden});
  final ChartSeries series;
  final Set<String> hidden;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    Widget item(String key, String label, int total, Widget swatch) => Tooltip(
      message: l10n.adminChartToggle,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => ref.read(chartHiddenSeriesProvider.notifier).toggle(key),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: hidden.contains(key) ? 0.4 : 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                swatch,
                const SizedBox(width: 8),
                Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                const SizedBox(width: 6),
                Text(l10n.adminChartTotal(total), style: TextStyle(fontSize: 12, color: colors.muted)),
              ],
            ),
          ),
        ),
      ),
    );
    int sum(List<int> l) => l.fold(0, (a, b) => a + b);
    return Wrap(
      spacing: 4,
      children: [
        item('posts', l10n.adminChartPosts, sum(series.posts),
            Container(width: 20, height: 4, decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(2)))),
        item('users', l10n.adminChartUsers, sum(series.users),
            Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < 3; i++) Container(width: 5, height: 2, margin: const EdgeInsets.only(right: 2), color: colors.fg)])),
      ],
    );
  }
}

/// « À traiter » (propositions, signalements, suspendus) puis donut des catégories.
class WorkCard extends ConsumerWidget {
  const WorkCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pending = ref.watch(pendingSuggestionsCountProvider);
    final late = ref.watch(overdueSuggestionsCountProvider);
    final groups = ref.watch(openReportGroupsCountProvider);
    final suspended = (ref.watch(allUsersProvider).value ?? const <AppUser>[]).where((u) => u.isSuspended).length;
    final items = [
      if (pending > 0)
        _WorkItem(
          icon: Icons.merge_type,
          text: l10n.adminWorkSuggestions(pending),
          extra: late > 0 ? ToneChip(label: l10n.adminWorkLate(late), tone: Tone.danger, icon: Icons.schedule) : null,
          onTap: () => context.go(Routes.adminSuggestions),
        ),
      if (groups > 0)
        _WorkItem(icon: Icons.flag_outlined, danger: true, text: l10n.adminWorkReports(groups), onTap: () => context.go(Routes.adminReports)),
      if (suspended > 0)
        _WorkItem(
          icon: Icons.block,
          muted: true,
          text: l10n.adminWorkSuspended(suspended),
          onTap: () {
            ref.read(tableQueryProvider('users').notifier).setFilter('status', 'suspended');
            context.go(Routes.adminUsers);
          },
        ),
    ];
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminSectionTitle(l10n.adminWorkTitle),
          if (items.isEmpty) const _NothingToDo() else ...items,
          const SizedBox(height: 24),
          AdminSectionTitle(l10n.adminDonutTitle),
          const CategoryDonut(),
        ],
      ),
    );
  }
}

class _NothingToDo extends StatelessWidget {
  const _NothingToDo();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: context.colors.surface, borderRadius: BorderRadius.circular(12)),
    child: Row(
      children: [
        Icon(Icons.done_all, color: context.primaryInk),
        const SizedBox(width: 8),
        Expanded(child: Text(context.l10n.adminWorkNone, style: TextStyle(fontSize: 14, color: context.colors.muted))),
      ],
    ),
  );
}

class _WorkItem extends StatelessWidget {
  const _WorkItem({required this.icon, required this.text, required this.onTap, this.extra, this.danger = false, this.muted = false});

  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final Widget? extra;
  final bool danger;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = danger ? colors.like : (muted ? colors.muted : context.primaryInk);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
            if (extra != null) ...[extra!, const SizedBox(width: 6)],
            Icon(Icons.chevron_right, color: colors.muted),
          ],
        ),
      ),
    );
  }
}

/// Top 5 des spots : par posts (`/admin/stats`) ou par note (temps réel).
class TopSpotsCard extends ConsumerWidget {
  const TopSpotsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final byRating = ref.watch(topByRatingProvider);
    final spotsById = ref.watch(spotsByIdProvider);
    final stats = ref.watch(adminStatsProvider).value;
    final rows = byRating
        ? [for (final s in topSpotsByRating(spotsById.values.where((s) => !s.isMerged))) (s.id, s.title, s.ratingAverage)]
        : (stats?.topSpots.isNotEmpty ?? false)
            ? [for (final t in stats!.topSpots) (t.spotId, t.title, t.postCount.toDouble())]
            // Sans l'API : nombre de posts tenu à jour sur chaque spot.
            : [
                for (final s in sortedBy(spotsById.values.where((s) => !s.isMerged), (s) => s.postCount, ascending: false).take(5))
                  (s.id, s.title, s.postCount.toDouble()),
              ];
    final max = rows.fold<double>(1, (m, r) => r.$3 > m ? r.$3 : m);
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: AdminSectionTitle(l10n.adminTopTitle, bottom: 0)),
              AdminSegmented<bool>(
                items: [SegmentItem(false, l10n.adminTopByPosts), SegmentItem(true, l10n.adminTopByRating)],
                value: byRating,
                onChanged: ref.read(topByRatingProvider.notifier).set,
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Column(
              key: ValueKey(byRating),
              children: [
                for (var i = 0; i < rows.length; i++)
                  _TopRow(
                    rank: i + 1,
                    spot: spotsById[rows[i].$1],
                    title: rows[i].$2,
                    value: rows[i].$3,
                    max: max,
                    byRating: byRating,
                    onTap: () => openSpotEditor(context, rows[i].$1),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopRow extends StatelessWidget {
  const _TopRow({
    required this.rank,
    required this.spot,
    required this.title,
    required this.value,
    required this.max,
    required this.byRating,
    required this.onTap,
  });

  final int rank;
  final Spot? spot;
  final String title;
  final double value;
  final double max;
  final bool byRating;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              child: Text('$rank', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, color: colors.muted)),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: NetworkMedia(
                url: spot?.coverUrl,
                width: 40,
                height: 40,
                fallbackIcon: spot == null ? Icons.place_outlined : categoryIcon(spot!.category),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: value / max),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, _) => LinearProgressIndicator(
                        value: v,
                        minHeight: 6,
                        color: colors.primary,
                        backgroundColor: colors.surface2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 84,
              child: Text(
                byRating ? '★ ${value.toStringAsFixed(1)}' : l10n.adminPostsCount(value.round()),
                textAlign: TextAlign.right,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Les 6 dernières actions du journal, lien « Voir tout ».
class RecentAuditCard extends ConsumerWidget {
  const RecentAuditCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final entries = ref.watch(adminAuditLogProvider);
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: AdminSectionTitle(l10n.adminRecentTitle, bottom: 0)),
              TextButton(
                onPressed: () => context.go(Routes.adminAudit),
                child: Text(l10n.commonSeeAll, style: TextStyle(color: context.primaryInk, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          entries.when(
            loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
            error: (e, _) => ErrorView(error: e),
            data: (list) => Column(children: [for (final e in list.take(6)) AuditRow(entry: e, compact: true)]),
          ),
        ],
      ),
    );
  }
}
