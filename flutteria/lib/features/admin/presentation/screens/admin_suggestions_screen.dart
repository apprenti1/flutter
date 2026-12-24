import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../domain/admin_rules.dart';
import '../providers/admin_filters.dart';
import '../providers/admin_providers.dart';
import '../widgets/common/admin_fields.dart';
import '../widgets/common/admin_ui.dart';
import '../widgets/suggestions/suggestion_card.dart';

/// Propositions de modification (BO-05, MOD-04, MOD-05) : onglets par statut,
/// recherche, une carte par proposition avec le diff champ par champ.
class AdminSuggestionsScreen extends ConsumerWidget {
  const AdminSuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final all = ref.watch(adminSuggestionsProvider);
    return AdminPage(
      children: [
        AdminPageHeader(title: l10n.adminSugTitle, subtitle: l10n.adminSugSubtitle),
        const _ModeBanner(),
        const SizedBox(height: 20),
        const _Toolbar(),
        const SizedBox(height: 20),
        all.when(
          loading: () => const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator())),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(adminSuggestionsProvider)),
          data: (list) => _SuggestionList(all: list),
        ),
      ],
    );
  }
}

/// Bandeau « les propositions sont relues avant publication » (+ retard 48 h).
class _ModeBanner extends ConsumerWidget {
  const _ModeBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final late = ref.watch(overdueSuggestionsCountProvider);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_user_outlined, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(l10n.adminSugModeOn, style: const TextStyle(fontSize: 14))),
          if (late > 0)
            Tooltip(
              message: l10n.adminSugOverdueHint,
              child: ToneChip(label: l10n.adminWorkLate(late), tone: Tone.danger, icon: Icons.schedule),
            ),
        ],
      ),
    );
  }
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(suggestionsFilterProvider);
    final list = ref.watch(adminSuggestionsProvider).value ?? const <EditSuggestion>[];
    int count(SuggestionStatus st) => list.where((s) => s.status == st).length;
    final notifier = ref.read(suggestionsFilterProvider.notifier);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        AdminSegmented<SuggestionStatus>(
          items: [
            SegmentItem(SuggestionStatus.pending, l10n.adminSugTabPending, count: count(SuggestionStatus.pending)),
            SegmentItem(SuggestionStatus.approved, l10n.adminSugTabApproved, count: count(SuggestionStatus.approved)),
            SegmentItem(SuggestionStatus.rejected, l10n.adminSugTabRejected, count: count(SuggestionStatus.rejected)),
          ],
          value: filter.status,
          onChanged: notifier.setStatus,
        ),
        AdminSearchField(hint: l10n.adminSugSearch, value: filter.q, onChanged: notifier.setQuery),
      ],
    );
  }
}

class _SuggestionList extends ConsumerWidget {
  const _SuggestionList({required this.all});
  final List<EditSuggestion> all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(suggestionsFilterProvider);
    final spots = ref.watch(spotsByIdProvider);
    final users = ref.watch(adminUsersByIdProvider);
    final list = [
      for (final s in all)
        if (s.status == filter.status &&
            matchesQuery(filter.q, [
              spots[s.spotId]?.title ?? s.spotId,
              users[s.authorId]?.displayName ?? '',
              users[s.authorId]?.handle ?? '',
              s.reason,
            ]))
          s,
    ];
    final Widget child;
    if (list.isEmpty && filter.q.isNotEmpty) {
      child = AdminFilteredEmpty(onReset: () => ref.read(suggestionsFilterProvider.notifier).setQuery(''));
    } else if (list.isEmpty) {
      child = AdminCard(
        padding: EdgeInsets.zero,
        child: AdminEmpty(
          icon: Icons.merge_type,
          title: switch (filter.status) {
            SuggestionStatus.pending => l10n.adminSugEmptyPending,
            SuggestionStatus.approved => l10n.adminSugEmptyApproved,
            SuggestionStatus.rejected => l10n.adminSugEmptyRejected,
          },
          hint: l10n.adminSugEmptyHint,
        ),
      );
    } else {
      child = Column(
        children: [
          for (final s in list)
            Padding(
              key: ValueKey(s.id),
              padding: const EdgeInsets.only(bottom: 20),
              child: SuggestionCard(suggestion: s),
            ),
        ],
      );
    }
    // Changement d'onglet en fondu.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: KeyedSubtree(key: ValueKey('${filter.status}-${list.length}'), child: child),
    );
  }
}
