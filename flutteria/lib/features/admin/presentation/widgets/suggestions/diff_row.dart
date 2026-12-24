// Une ligne du diff d'une proposition (BO-05) : champ, « Avant » → « Après ».
// Texte : partie changée barrée / surlignée ; tags : ajoutés et retirés ;
// catégorie : pastilles ; position : coordonnées, distance et mini-carte.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/widgets/category_chip.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';
import '../common/admin_format.dart';
import '../common/admin_map.dart';
import '../common/admin_ui.dart';

/// Valeur lisible d'un champ (avertissement « la fiche a changé »).
String plainValue(AppLocalizations l10n, String field, Object? value) {
  if (field == 'category' && value is String) return categoryLabel(l10n, Category.fromWire(value));
  if (field == 'tags' && value is List) return value.map((t) => '#$t').join(' ');
  if (field == 'location') {
    final p = positionOf(value);
    return p == null ? '—' : '${p.lat.toStringAsFixed(5)}, ${p.lng.toStringAsFixed(5)}';
  }
  return value?.toString() ?? '—';
}

class DiffRow extends StatelessWidget {
  const DiffRow({super.key, required this.field, required this.change, this.spot, this.pending = false});

  final String field;
  final FieldChange change;

  /// Fiche actuelle (null si le spot a été supprimé).
  final Spot? spot;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (before, after) = _values(context);
    final from = positionOf(change.from), to = positionOf(change.to);
    final stale = pending && spot != null && isStale(spot!, field, change.from);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 640
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 110, child: _FieldLabel(fieldLabel(l10n, field))),
                      Expanded(child: _DiffBox(before: true, child: before)),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
                        child: Icon(Icons.arrow_forward, size: 18, color: context.colors.muted),
                      ),
                      Expanded(child: _DiffBox(before: false, child: after)),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _FieldLabel(fieldLabel(l10n, field)),
                      const SizedBox(height: 4),
                      _DiffBox(before: true, child: before),
                      const SizedBox(height: 6),
                      _DiffBox(before: false, child: after),
                    ],
                  ),
          ),
          if (field == 'location' && from != null && to != null) ...[
            const SizedBox(height: 8),
            MoveMap(from: from, to: to, beforeLabel: l10n.adminSugBefore, afterLabel: l10n.adminSugAfter),
          ],
          if (stale) ...[
            const SizedBox(height: 8),
            _StaleWarning(text: l10n.adminSugStale(plainValue(l10n, field, currentSpotValue(spot!, field)))),
          ],
        ],
      ),
    );
  }

  (Widget, Widget) _values(BuildContext context) {
    final l10n = context.l10n;
    switch (field) {
      case 'tags':
        final from = (change.from as List?)?.map((e) => '$e').toList() ?? const <String>[];
        final to = (change.to as List?)?.map((e) => '$e').toList() ?? const <String>[];
        return (
          _TagList(tags: from, other: to, removed: true),
          _TagList(tags: to, other: from, removed: false),
        );
      case 'category':
        String label(Object? v) => v is String ? categoryLabel(l10n, Category.fromWire(v)) : '—';
        IconData icon(Object? v) => v is String ? categoryIcon(Category.fromWire(v)) : Icons.help_outline;
        return (
          Align(alignment: Alignment.centerLeft, child: ToneChip(label: label(change.from), icon: icon(change.from), tone: Tone.danger, strike: true)),
          Align(alignment: Alignment.centerLeft, child: ToneChip(label: label(change.to), icon: icon(change.to), tone: Tone.ok)),
        );
      case 'location':
        final from = positionOf(change.from), to = positionOf(change.to);
        const mono = TextStyle(fontFamily: 'monospace', fontSize: 12);
        return (
          Text(plainValue(l10n, field, change.from), style: mono),
          Text.rich(
            TextSpan(
              text: plainValue(l10n, field, change.to),
              style: mono,
              children: [
                if (from != null && to != null)
                  TextSpan(
                    text: '  ${l10n.adminSugMoved(metersBetween(from, to))}',
                    style: const TextStyle(fontFamily: null, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ),
        );
      default:
        final d = textDiff(change.from?.toString() ?? '', change.to?.toString() ?? '');
        return (
          _DiffText(prefix: d.prefix, changed: d.removed, suffix: d.suffix, removed: true),
          _DiffText(prefix: d.prefix, changed: d.inserted, suffix: d.suffix, removed: false),
        );
    }
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: context.colors.muted),
    ),
  );
}

/// Encadré rouge (avant) ou de la couleur principale (après).
class _DiffBox extends StatelessWidget {
  const _DiffBox({required this.before, required this.child});
  final bool before;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = before ? colors.like : colors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (before ? context.l10n.adminSugBefore : context.l10n.adminSugAfter).toUpperCase(),
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: colors.muted),
          ),
          const SizedBox(height: 2),
          DefaultTextStyle.merge(style: const TextStyle(fontSize: 14), child: child),
        ],
      ),
    );
  }
}

/// Texte avec la partie changée barrée en rouge ou surlignée.
class _DiffText extends StatelessWidget {
  const _DiffText({required this.prefix, required this.changed, required this.suffix, required this.removed});
  final String prefix;
  final String changed;
  final String suffix;
  final bool removed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (prefix.isEmpty && changed.isEmpty && suffix.isEmpty) return const Text('—');
    final style = removed
        ? TextStyle(color: colors.like, decoration: TextDecoration.lineThrough, backgroundColor: colors.like.withValues(alpha: 0.15))
        : TextStyle(fontWeight: FontWeight.w600, backgroundColor: colors.primary.withValues(alpha: 0.3));
    return Text.rich(TextSpan(children: [TextSpan(text: prefix), TextSpan(text: changed, style: style), TextSpan(text: suffix)]));
  }
}

class _TagList extends StatelessWidget {
  const _TagList({required this.tags, required this.other, required this.removed});
  final List<String> tags;
  final List<String> other;
  final bool removed;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const Text('—');
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final t in tags)
          other.contains(t)
              ? ToneChip(label: '#$t')
              : (removed
                  ? ToneChip(label: '−$t', tone: Tone.danger, strike: true)
                  : ToneChip(label: '+$t', tone: Tone.ok)),
      ],
    );
  }
}

class _StaleWarning extends StatelessWidget {
  const _StaleWarning({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: context.colors.star.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
    child: Row(
      children: [
        const Icon(Icons.warning_amber_rounded, size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
      ],
    ),
  );
}
