// Les 6 indicateurs du tableau de bord (BO-02) : valeur de `GET /admin/stats`,
// tendance calculée sur les listes temps réel, clic → page correspondante.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/router/routes.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';
import '../../providers/admin_filters.dart';
import '../../providers/admin_providers.dart';
import '../common/admin_format.dart';

/// Un indicateur : libellé, icône, valeur, tendance, page cible.
class Kpi {
  const Kpi({
    required this.label,
    required this.icon,
    required this.value,
    required this.trend,
    required this.route,
    this.window = 7,
    this.invert = false,
    this.preset,
  });

  final String label;
  final IconData icon;
  final int? value;
  final int trend;
  final String route;

  /// Fenêtre de comparaison en jours (7 ou 30).
  final int window;

  /// Hausse = mauvais signe (signalements, propositions en attente).
  final bool invert;

  /// Filtre à appliquer en arrivant (table, nom du filtre, valeur).
  final (String, String, String)? preset;
}

class KpiGrid extends ConsumerWidget {
  const KpiGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stats = ref.watch(adminStatsProvider).value;
    final now = ref.watch(adminClockProvider)();
    final users = ref.watch(allUsersProvider).value ?? const <AppUser>[];
    final spots = ref.watch(allSpotsProvider).value ?? const <Spot>[];
    final posts = ref.watch(adminPostsProvider).value ?? const <Post>[];
    final reports = (ref.watch(adminReportsProvider).value ?? const <Report>[]).where((r) => r.status == ReportStatus.open);
    final pending = (ref.watch(adminSuggestionsProvider).value ?? const <EditSuggestion>[])
        .where((s) => s.status == SuggestionStatus.pending);
    final videos = posts.where((p) => p.hasVideo);
    // Sans réponse de l'API (hors ligne, erreur), on compte dans les flux temps réel.
    int? live<T>(AsyncValue<List<T>> v, [bool Function(T)? where]) =>
        v.whenOrNull(data: (list) => where == null ? list.length : list.where(where).length);
    final kpis = [
      Kpi(label: l10n.adminKpiUsers, icon: Icons.people_outline, value: stats?.users ?? live(ref.watch(allUsersProvider)), window: 30,
          trend: trendPercent(users.map((u) => u.createdAt), 30, now), route: Routes.adminUsers),
      Kpi(label: l10n.adminKpiSpots, icon: Icons.place_outlined, value: stats?.spots ?? live(ref.watch(allSpotsProvider)), window: 30,
          trend: trendPercent(spots.map((s) => s.createdAt), 30, now), route: Routes.adminSpots),
      Kpi(label: l10n.adminKpiPosts, icon: Icons.photo_library_outlined, value: stats?.posts ?? live(ref.watch(adminPostsProvider)),
          trend: trendPercent(posts.map((p) => p.createdAt), 7, now), route: Routes.adminPosts),
      Kpi(label: l10n.adminKpiVideos, icon: Icons.videocam_outlined, value: stats?.videoPosts ?? live(ref.watch(adminPostsProvider), (Post p) => p.hasVideo),
          trend: trendPercent(videos.map((p) => p.createdAt), 7, now), route: Routes.adminPosts,
          preset: ('posts', 'media', 'video')),
      Kpi(label: l10n.adminKpiReports, icon: Icons.outlined_flag, value: stats?.openReports ?? live(ref.watch(adminReportsProvider), (Report r) => r.status == ReportStatus.open), invert: true,
          trend: trendPercent(reports.map((r) => r.createdAt), 7, now), route: Routes.adminReports),
      Kpi(label: l10n.adminKpiSuggestions, icon: Icons.merge_type, value: stats?.pendingSuggestions ?? live(ref.watch(adminSuggestionsProvider), (EditSuggestion s) => s.status == SuggestionStatus.pending), invert: true,
          trend: trendPercent(pending.map((s) => s.createdAt), 7, now), route: Routes.adminSuggestions),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final columns = w >= 1200 ? 6 : (w >= 640 ? 3 : 2);
        final cardWidth = (w - 16 * (columns - 1)) / columns;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [for (final k in kpis) SizedBox(width: cardWidth, child: KpiCard(kpi: k))],
        );
      },
    );
  }
}

/// Carte d'un indicateur, qui se soulève au survol (maquette `hover:-translate-y-0.5`).
class KpiCard extends ConsumerStatefulWidget {
  const KpiCard({super.key, required this.kpi});
  final Kpi kpi;

  @override
  ConsumerState<KpiCard> createState() => _KpiCardState();
}

class _KpiCardState extends ConsumerState<KpiCard> {
  bool _hover = false;

  void _open() {
    final preset = widget.kpi.preset;
    if (preset != null) ref.read(tableQueryProvider(preset.$1).notifier).setFilter(preset.$2, preset.$3);
    context.go(widget.kpi.route);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final k = widget.kpi;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedSlide(
        offset: Offset(0, _hover ? -0.02 : 0),
        duration: const Duration(milliseconds: 150),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [if (_hover) BoxShadow(color: colors.fg.withValues(alpha: 0.12), blurRadius: 18, offset: const Offset(0, 6))],
          ),
          child: Material(
            color: colors.bg,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: colors.line)),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _open,
              child: Padding(padding: const EdgeInsets.all(16), child: _KpiBody(kpi: k)),
            ),
          ),
        ),
      ),
    );
  }
}

class _KpiBody extends StatelessWidget {
  const _KpiBody({required this.kpi});
  final Kpi kpi;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final value = kpi.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(kpi.label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: colors.muted)),
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: colors.surface2, borderRadius: BorderRadius.circular(12)),
              child: Icon(kpi.icon, size: 19),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Fondu quand la valeur change (temps réel).
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            value == null ? '—' : NumberFormat.decimalPattern(context.languageCode).format(value),
            key: ValueKey(value),
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.5),
          ),
        ),
        const SizedBox(height: 12),
        _Trend(kpi: kpi),
      ],
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({required this.kpi});
  final Kpi kpi;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final pct = kpi.trend;
    final flat = pct == 0, up = pct > 0;
    final good = up != kpi.invert;
    final color = flat ? colors.muted : (good ? context.primaryInk : colors.like);
    final icon = flat ? Icons.remove : (up ? Icons.trending_up : Icons.trending_down);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Icon(icon, size: 16, color: color),
        Text(
          flat ? l10n.adminKpiFlat : '${up ? '+' : ''}$pct %',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color),
        ),
        Text(kpi.window == 30 ? l10n.adminKpiVs30 : l10n.adminKpiVs7, style: TextStyle(fontSize: 12, color: colors.muted)),
      ],
    );
  }
}
