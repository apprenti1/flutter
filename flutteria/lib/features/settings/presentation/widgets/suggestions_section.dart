import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/navigation.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/category_chip.dart';
import '../../../../core/widgets/network_media.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../providers/settings_providers.dart';
import 'settings_common.dart';

/// « Mes propositions » : mes modifications de spots et leur statut.
class SuggestionsSection extends ConsumerWidget {
  const SuggestionsSection({super.key, this.desktop = false});

  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (desktop) ...[
          SettingsTitle(title: l10n.settingsSuggestions, description: l10n.settingsSuggestionsDesc),
          const SizedBox(height: 24),
        ] else
          SectionLabel(l10n.settingsSuggestions),
        AsyncValueView<List<EditSuggestion>>(
          value: ref.watch(mySuggestionsProvider),
          onRetry: () => ref.invalidate(mySuggestionsProvider),
          data: (list) => list.isEmpty
              ? Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.line),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(l10n.settingsNoSuggestions, textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: colors.muted)),
                )
              : Column(children: [for (final s in list) SuggestionCard(suggestion: s)]),
        ),
      ],
    );
  }
}

/// Une proposition : spot, date, statut, puis le diff « avant → après ».
class SuggestionCard extends ConsumerWidget {
  const SuggestionCard({super.key, required this.suggestion});

  final EditSuggestion suggestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final spot = ref.watch(spotsByIdProvider.select((m) => m[suggestion.spotId]));
    final date = suggestion.createdAt;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(border: Border.all(color: colors.line), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.openSpot(suggestion.spotId),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: NetworkMedia(url: spot?.coverUrl, width: 40, height: 40),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(spot?.title ?? suggestion.spotId, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (date != null)
                        Text(DateFormat.yMMMd(context.languageCode).format(date),
                            style: TextStyle(fontSize: 12, color: colors.muted)),
                    ],
                  ),
                ),
                StatusBadge(status: suggestion.status),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final entry in suggestion.changes.entries) _ChangeLine(field: entry.key, change: entry.value),
          if (suggestion.reason.isNotEmpty)
            Text('« ${suggestion.reason} »', style: TextStyle(fontSize: 12, color: colors.muted)),
          if (suggestion.status == SuggestionStatus.rejected && (suggestion.rejectReason ?? '').isNotEmpty)
            Text(l10n.settingsRejectReason(suggestion.rejectReason!), style: TextStyle(fontSize: 12, color: colors.like)),
        ],
      ),
    );
  }
}

/// « Nom : ~~ancien~~ → nouveau ».
class _ChangeLine extends StatelessWidget {
  const _ChangeLine({required this.field, required this.change});

  final String field;
  final FieldChange change;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final label = switch (field) {
      'title' => l10n.settingsFieldTitle,
      'description' => l10n.settingsFieldDescription,
      'category' => l10n.settingsFieldCategory,
      'address' => l10n.settingsFieldAddress,
      'location' => l10n.settingsFieldLocation,
      'tags' => l10n.settingsFieldTags,
      _ => field,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 12),
          children: [
            TextSpan(text: '$label : ', style: const TextStyle(fontWeight: FontWeight.w700)),
            TextSpan(
              text: diffValue(l10n, field, change.from),
              style: TextStyle(color: colors.muted, decoration: TextDecoration.lineThrough),
            ),
            const TextSpan(text: ' → '),
            TextSpan(text: diffValue(l10n, field, change.to), style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

/// Valeur lisible d'un champ du diff (catégorie traduite, tags, coordonnées).
String diffValue(AppLocalizations l10n, String field, Object? value) {
  if (value == null) return '—';
  if (field == 'category' && value is String) return categoryLabel(l10n, Category.fromWire(value));
  if (value is List) return value.map((t) => '#$t').join(' ');
  if (value is Map && value['lat'] is num && value['lng'] is num) {
    return '${(value['lat'] as num).toStringAsFixed(5)}, ${(value['lng'] as num).toStringAsFixed(5)}';
  }
  final text = value.toString();
  return text.isEmpty ? '—' : text;
}

/// Pastille de statut : en attente (jaune), acceptée (couleur d'action), refusée (rouge).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final SuggestionStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final (label, color) = switch (status) {
      SuggestionStatus.pending => (l10n.settingsStatusPending, colors.star),
      SuggestionStatus.approved => (l10n.settingsStatusApproved, colors.primary),
      SuggestionStatus.rejected => (l10n.settingsStatusRejected, colors.like),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(99)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.fg)),
    );
  }
}
