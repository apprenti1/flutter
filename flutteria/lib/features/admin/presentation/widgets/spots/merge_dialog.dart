// Fusion de doublons (SPOT-22, MOD-15) : source → cible, recherche de la
// cible (doublons à 50 m d'abord), résumé, avertissement > 200 m (décision 28).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/widgets/category_chip.dart';
import '../../../../../core/widgets/network_media.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';
import '../../providers/admin_actions.dart';
import '../../providers/admin_providers.dart';
import '../common/admin_feedback.dart';
import '../common/admin_fields.dart';
import '../common/admin_format.dart';
import '../common/admin_ui.dart';

class MergeDialog extends ConsumerStatefulWidget {
  const MergeDialog({super.key, required this.sourceId, this.targetId});
  final String sourceId;
  final String? targetId;

  @override
  ConsumerState<MergeDialog> createState() => _MergeDialogState();
}

class _MergeDialogState extends ConsumerState<MergeDialog> {
  // État local de la modale : source, cible choisie, recherche.
  late String _sourceId = widget.sourceId;
  late String? _targetId = widget.targetId;
  String _q = '';
  bool _busy = false;

  Future<void> _merge(Spot source, Spot target) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    MergeResult? result;
    final ok = await runAdminAction(
      context,
      () async => result = await ref.read(adminActionsProvider).mergeSpots(source.id, target.id),
      success: () => l10n.adminMergeDone(source.title, target.title, result?.movedPosts ?? 0),
      icon: Icons.merge,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final byId = ref.watch(spotsByIdProvider);
    final source = byId[_sourceId];
    final target = _targetId == null ? null : byId[_targetId];
    final width = MediaQuery.sizeOf(context).width;
    return Dialog(
      backgroundColor: context.colors.bg,
      insetPadding: EdgeInsets.all(width < 600 ? 12 : 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 768),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminLayerHeader(title: l10n.adminMergeTitle, icon: Icons.merge),
            if (source == null || source.isMerged)
              AdminEmpty(icon: Icons.delete_outline, title: l10n.adminEditGone)
            else
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Pair(
                        source: source,
                        target: target,
                        onSwap: target == null
                            ? null
                            : () => setState(() {
                                _sourceId = target.id;
                                _targetId = source.id;
                              }),
                        onChange: () => setState(() => _targetId = null),
                      ),
                      if (target == null)
                        _Picker(source: source, query: _q, onQuery: (v) => setState(() => _q = v), onPick: (id) => setState(() => _targetId = id))
                      else
                        _Summary(source: source, target: target),
                    ],
                  ),
                ),
              ),
            _Footer(
              onConfirm: source != null && target != null && !_busy ? () => _merge(source, target) : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Mini-fiche d'un spot (image, nom, catégorie, posts, adresse).
class SpotMini extends StatelessWidget {
  const SpotMini({super.key, required this.spot, this.trailing});
  final Spot spot;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = TextStyle(fontSize: 12, color: context.colors.muted);
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: NetworkMedia(url: spot.coverUrl, width: 48, height: 48, fallbackIcon: categoryIcon(spot.category)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(spot.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('${categoryLabel(l10n, spot.category)} · ${l10n.adminPostsCount(spot.postCount)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
              Text(spot.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair({required this.source, required this.target, required this.onSwap, required this.onChange});
  final Spot source;
  final Spot? target;
  final VoidCallback? onSwap;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    Widget box({required String title, required Color accent, required Widget child, bool dashed = false}) => Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: dashed ? null : accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: dashed ? colors.line : accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: accent)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
    final t = target;
    final sourceBox = box(title: l10n.adminMergeSource, accent: colors.like, child: SpotMini(spot: source));
    final targetBox = box(
      title: l10n.adminMergeTarget,
      accent: context.primaryInk,
      dashed: t == null,
      child: t == null
          ? Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l10n.adminMergePick, style: TextStyle(color: colors.muted)))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SpotMini(spot: t, trailing: TextButton(onPressed: onChange, child: Text(l10n.adminMergeChange))),
                const SizedBox(height: 6),
                Text(l10n.adminMergeDistance(metersBetween(source.location, t.location)), style: TextStyle(fontSize: 12, color: colors.muted)),
              ],
            ),
    );
    final swap = IconButton.outlined(tooltip: l10n.adminMergeSwap, onPressed: onSwap, icon: const Icon(Icons.swap_horiz));
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth >= 600
          ? Row(children: [Expanded(child: sourceBox), Padding(padding: const EdgeInsets.all(8), child: swap), Expanded(child: targetBox)])
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [sourceBox, Center(child: swap), targetBox]),
    );
  }
}

class _Picker extends ConsumerWidget {
  const _Picker({required this.source, required this.query, required this.onQuery, required this.onPick});
  final Spot source;
  final String query;
  final ValueChanged<String> onQuery;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final spots = ref.watch(allSpotsProvider).value ?? const <Spot>[];
    final others = [
      for (final s in spots)
        if (s.id != source.id) (s, metersBetween(source.location, s.location)),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    final near = others.where((o) => o.$2 <= duplicateRadiusMeters).toList();
    final (title, list) = query.trim().isNotEmpty
        ? (l10n.adminMergeResults, others.where((o) => matchesQuery(query, [o.$1.title, o.$1.address])).take(8).toList())
        : near.isNotEmpty
            ? (l10n.adminMergeNear(duplicateRadiusMeters), near)
            : (l10n.adminMergeNoneNear(duplicateRadiusMeters), others.take(4).toList());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        AdminSearchField(hint: l10n.adminMergeSearch, value: query, onChanged: onQuery, width: double.infinity),
        const SizedBox(height: 12),
        Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.muted)),
        const SizedBox(height: 4),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.adminMergeNoResults, textAlign: TextAlign.center, style: TextStyle(color: colors.muted)),
          ),
        for (final (s, m) in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Material(
              color: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: colors.line)),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onPick(s.id),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: SpotMini(
                    spot: s,
                    trailing: Text(
                      l10n.adminMergeDistance(m),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: m <= duplicateRadiusMeters ? colors.like : colors.muted),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.source, required this.target});
  final Spot source;
  final Spot target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final distance = metersBetween(source.location, target.location);
    final tags = {...target.tags, ...source.tags}.map((t) => '#$t').join(' ');
    final groups = ref.watch(reportGroupsProvider).value ?? const <ReportGroup>[];
    final reports = groups.where((g) => g.key == groupKey(ReportTargetType.spot, source.id)).firstOrNull?.openCount ?? 0;
    Widget line(IconData icon, String text, {Color? color}) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: color ?? context.primaryInk),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(fontSize: 14, color: color))),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (distance > farMergeMeters) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: colors.star.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.adminMergeFar(distance), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.adminMergeSummary, style: const TextStyle(fontWeight: FontWeight.w700)),
              line(Icons.redo, l10n.adminMergeSPosts(source.postCount, target.title)),
              line(Icons.star_outline, l10n.adminMergeSRatings(source.ratingCount + target.ratingCount, mergedRating(source, target).toStringAsFixed(1))),
              if (tags.isNotEmpty) line(Icons.sell_outlined, l10n.adminMergeSTags(tags)),
              if (reports > 0) line(Icons.flag_outlined, l10n.adminMergeSReports(reports)),
              line(Icons.delete_outline, l10n.adminMergeSDelete(source.title), color: colors.like),
            ],
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.onConfirm});
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(color: colors.surface, border: Border(top: BorderSide(color: colors.line))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          AdminButton(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
          const SizedBox(width: 8),
          AdminButton(label: l10n.adminMergeConfirm, icon: Icons.merge, kind: AdminButtonKind.primary, onPressed: onConfirm),
        ],
      ),
    );
  }
}
