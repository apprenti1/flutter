import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/admin_rules.dart';
import '../providers/admin_filters.dart';
import '../providers/admin_providers.dart';
import '../widgets/audit/audit_row.dart';
import '../widgets/common/admin_feedback.dart';
import '../widgets/common/admin_fields.dart';
import '../widgets/common/admin_format.dart';
import '../widgets/common/admin_ui.dart';

/// Journal d'audit (BO-10, MOD-17) en temps réel : filtres par auteur, type
/// d'action, période et texte ; groupé par jour ; export CSV (presse-papiers).
class AdminAuditScreen extends ConsumerWidget {
  const AdminAuditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final log = ref.watch(adminAuditLogProvider);
    final list = filteredAudit(context, ref);
    return AdminPage(
      children: [
        AdminPageHeader(
          title: l10n.adminAuditTitle,
          subtitle: l10n.adminAuditSubtitle,
          trailing: [
            AdminButton(
              label: l10n.adminAuditExport,
              icon: Icons.download_outlined,
              onPressed: list.isEmpty ? null : () => _export(context, ref, list),
            ),
          ],
        ),
        _AuditToolbar(count: list.length),
        const SizedBox(height: 16),
        log.when(
          loading: () => const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator())),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(adminAuditLogProvider)),
          data: (_) => list.isEmpty
              ? AdminFilteredEmpty(onReset: ref.read(tableQueryProvider('audit').notifier).reset)
              : _AuditDays(entries: list),
        ),
      ],
    );
  }

  /// Copie le CSV (`;`) des lignes filtrées dans le presse-papiers.
  Future<void> _export(BuildContext context, WidgetRef ref, List<AuditEntry> list) async {
    final l10n = context.l10n;
    final look = AuditLookup.of(ref);
    final lines = [
      csvLine(['date', 'actor', 'action', 'target_type', 'target_id', 'description', 'details']),
      for (final a in list)
        csvLine([
          a.createdAt?.toIso8601String(),
          look.users[a.actorId]?.handle ?? a.actorId,
          a.action,
          a.targetType,
          a.targetId,
          auditSentence(l10n, a, look),
          auditDetails(l10n, a),
        ]),
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (context.mounted) showAdminToast(context, l10n.adminAuditExported(list.length), icon: Icons.download_outlined);
  }
}

/// Entrées qui passent les filtres (plus récentes d'abord).
List<AuditEntry> filteredAudit(BuildContext context, WidgetRef ref) {
  final l10n = context.l10n;
  final query = ref.watch(tableQueryProvider('audit'));
  final entries = ref.watch(adminAuditLogProvider).value ?? const <AuditEntry>[];
  final look = AuditLookup.of(ref);
  final now = ref.watch(adminClockProvider)();
  final actor = query.filter('actor'), kind = query.filter('kind');
  final period = AuditPeriod.values.byName(query.filter('period'));
  return [
    for (final a in entries)
      if ((actor == 'all' || a.actorId == actor) &&
          (kind == 'all' || auditKindOf(a.action)?.name == kind) &&
          inPeriod(a.createdAt, period, now) &&
          matchesQuery(query.q, [auditSentence(l10n, a, look), auditDetails(l10n, a)]))
        a,
  ];
}

String auditKindLabel(AppLocalizations l10n, AuditKind k) => switch (k) {
  AuditKind.suggestions => l10n.adminAuditKindSuggestions,
  AuditKind.reports => l10n.adminAuditKindReports,
  AuditKind.content => l10n.adminAuditKindContent,
  AuditKind.spots => l10n.adminAuditKindSpots,
  AuditKind.users => l10n.adminAuditKindUsers,
  AuditKind.settings => l10n.adminAuditKindSettings,
};

class _AuditToolbar extends ConsumerWidget {
  const _AuditToolbar({required this.count});
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(tableQueryProvider('audit'));
    final notifier = ref.read(tableQueryProvider('audit').notifier);
    final entries = ref.watch(adminAuditLogProvider).value ?? const <AuditEntry>[];
    final users = ref.watch(adminUsersByIdProvider);
    final actors = {for (final a in entries) a.actorId};
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AdminSearchField(hint: l10n.adminAuditSearch, value: query.q, onChanged: notifier.setQuery),
        AdminDropdown<String>(
          value: actors.contains(query.filter('actor')) ? query.filter('actor') : 'all',
          label: l10n.adminAuditActorAll,
          items: [
            ('all', l10n.adminAuditActorAll),
            for (final id in actors)
              (id, id == 'system' ? l10n.adminSystem : '${users[id]?.displayName ?? id} (@${users[id]?.handle ?? id})'),
          ],
          onChanged: (v) => notifier.setFilter('actor', v),
        ),
        AdminDropdown<String>(
          value: query.filter('kind'),
          label: l10n.adminAuditKindAll,
          items: [('all', l10n.adminAuditKindAll), for (final k in AuditKind.values) (k.name, auditKindLabel(l10n, k))],
          onChanged: (v) => notifier.setFilter('kind', v),
        ),
        AdminSegmented<String>(
          items: [
            SegmentItem('all', l10n.adminAuditPeriodAll),
            SegmentItem('today', l10n.adminAuditPeriodToday),
            SegmentItem('week', l10n.adminAuditPeriodWeek),
          ],
          value: query.filter('period'),
          onChanged: (v) => notifier.setFilter('period', v),
        ),
        Text(l10n.adminAuditCount(count), style: TextStyle(fontSize: 14, color: context.colors.muted)),
      ],
    );
  }
}

/// Une section par jour, chaque entrée dans une carte.
class _AuditDays extends StatelessWidget {
  const _AuditDays({required this.entries});
  final List<AuditEntry> entries;

  @override
  Widget build(BuildContext context) {
    final days = <String, List<AuditEntry>>{};
    for (final a in entries) {
      days.putIfAbsent(a.createdAt == null ? '—' : adminLongDay(context, a.createdAt!), () => []).add(a);
    }
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: day, value: items) in days.entries) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 8),
            child: Text(day.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: colors.muted)),
          ),
          AdminCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: colors.line),
                  AuditRow(key: ValueKey(items[i].id), entry: items[i]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
