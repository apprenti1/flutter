import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../domain/usecases/usecases.dart';
import '../../domain/admin_rules.dart';
import '../providers/admin_actions.dart';
import '../providers/admin_filters.dart';
import '../providers/admin_providers.dart';
import '../widgets/common/admin_feedback.dart';
import '../widgets/common/admin_fields.dart';
import '../widgets/common/admin_format.dart';
import '../widgets/common/admin_ui.dart';

/// Réglages de modération (MOD-18) : seuil de masquage automatique (admin
/// seulement, brouillon puis Enregistrer), impact, et règles fixes de l'app.
class AdminSettingsScreen extends ConsumerWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(moderationSettingsProvider);
    return AdminPage(
      children: [
        AdminPageHeader(title: l10n.adminSetTitle, subtitle: l10n.adminSetSubtitle),
        settings.when(
          loading: () => const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator())),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(moderationSettingsProvider)),
          data: (s) => LayoutBuilder(
            builder: (context, c) {
              final form = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_ThresholdCard(saved: s.autoHideThreshold), const SizedBox(height: 20), const _RulesCard(), const SizedBox(height: 20), _SaveBar(saved: s.autoHideThreshold)],
              );
              final impact = _ImpactCard(saved: s.autoHideThreshold);
              return c.maxWidth >= 1100
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Expanded(child: form), const SizedBox(width: 24), SizedBox(width: 340, child: impact)],
                    )
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [form, const SizedBox(height: 20), impact]);
            },
          ),
        ),
      ],
    );
  }
}

class _ThresholdCard extends ConsumerStatefulWidget {
  const _ThresholdCard({required this.saved});
  final int saved;

  @override
  ConsumerState<_ThresholdCard> createState() => _ThresholdCardState();
}

class _ThresholdCardState extends ConsumerState<_ThresholdCard> {
  late final _controller = TextEditingController(text: '${ref.read(thresholdDraftProvider) ?? widget.saved}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAdmin = ref.watch(adminIsAdminProvider);
    final raw = ref.watch(thresholdDraftProvider) ?? '${widget.saved}';
    // Brouillon remis à zéro (Annuler, Défauts, enregistré) : le champ suit.
    ref.listen(thresholdDraftProvider, (_, next) {
      final text = next ?? '${widget.saved}';
      if (_controller.text != text) _controller.text = text;
    });
    final value = parseThreshold(raw);
    void set(String v) => ref.read(thresholdDraftProvider.notifier).set(v);
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeading(
            icon: Icons.flag_outlined,
            title: l10n.adminSetReports,
            trailing: isAdmin ? null : ToneChip(label: l10n.adminSetAdminOnly, tone: Tone.warn, icon: Icons.lock_outline),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            children: [
              _ThresholdSlider(value: value, saved: widget.saved, enabled: isAdmin, onChanged: set),
              _ThresholdField(controller: _controller, value: value, saved: widget.saved, enabled: isAdmin, onChanged: set),
            ],
          ),
        ],
      ),
    );
  }
}

/// Seuil de masquage : titre, aide et curseur (3 à 10).
class _ThresholdSlider extends StatelessWidget {
  const _ThresholdSlider({required this.value, required this.saved, required this.enabled, required this.onChanged});

  /// Valeur saisie, `null` si hors bornes.
  final int? value;
  final int saved;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.adminSetThreshold, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(l10n.adminSetThresholdHelp, style: TextStyle(fontSize: 14, color: context.colors.muted)),
          Slider(
            value: (value ?? saved).toDouble(),
            min: thresholdMin.toDouble(),
            max: thresholdMax.toDouble(),
            divisions: thresholdMax - thresholdMin,
            label: '${value ?? saved}',
            onChanged: enabled ? (v) => onChanged('${v.round()}') : null,
          ),
        ],
      ),
    );
  }
}

/// Champ numérique du seuil, avec l'erreur de bornes ou la valeur actuelle.
class _ThresholdField extends StatelessWidget {
  const _ThresholdField({
    required this.controller,
    required this.value,
    required this.saved,
    required this.enabled,
    required this.onChanged,
  });

  final TextEditingController controller;
  final int? value;
  final int saved;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final changed = value != saved;
    return Tooltip(
      message: enabled ? '' : l10n.adminSetAdminOnly,
      child: SizedBox(
        width: 220,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 96,
                  child: TextField(
                    controller: controller,
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.right,
                    onChanged: onChanged,
                    decoration: adminInputDecoration(context),
                  ),
                ),
                const SizedBox(width: 8),
                Text(l10n.adminSetUnitReports, style: TextStyle(fontSize: 14, color: colors.muted)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value == null ? l10n.adminSetErrRange(thresholdMin, thresholdMax) : (changed ? l10n.adminSetCurrent('$saved') : ''),
              style: TextStyle(fontSize: 12, color: value == null ? colors.like : colors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Barre Enregistrer / Annuler / Valeurs par défaut.
class _SaveBar extends ConsumerWidget {
  const _SaveBar({required this.saved});
  final int saved;

  Future<void> _save(BuildContext context, WidgetRef ref, int value) async {
    final l10n = context.l10n;
    final ok = await runAdminAction(
      context,
      () => ref.read(adminActionsProvider).saveThreshold(value),
      success: () => l10n.adminSetSaved,
      icon: Icons.save_outlined,
    );
    if (ok) ref.read(thresholdDraftProvider.notifier).set(null);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final isAdmin = ref.watch(adminIsAdminProvider);
    final raw = ref.watch(thresholdDraftProvider);
    final value = raw == null ? saved : parseThreshold(raw);
    final dirty = raw != null && value != saved;
    final notifier = ref.read(thresholdDraftProvider.notifier);
    return AdminCard(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 260,
            child: Row(
              children: [
                Icon(dirty ? Icons.circle : Icons.check_circle_outline, size: dirty ? 8 : 18, color: dirty ? context.primaryInk : colors.muted),
                const SizedBox(width: 8),
                Text(dirty ? l10n.adminSetDirty : l10n.adminSetClean, style: TextStyle(fontSize: 14, fontWeight: dirty ? FontWeight.w600 : null, color: dirty ? null : colors.muted)),
              ],
            ),
          ),
          AdminButton(
            label: l10n.adminSetDefaults,
            icon: Icons.refresh,
            tooltip: isAdmin ? null : l10n.adminSetAdminOnly,
            onPressed: isAdmin
                ? () {
                    notifier.set('$thresholdDefault');
                    showAdminToast(context, l10n.adminSetDefaultsApplied, icon: Icons.refresh);
                  }
                : null,
          ),
          AdminButton(
            label: l10n.adminSetCancel,
            onPressed: raw == null
                ? null
                : () {
                    notifier.set(null);
                    showAdminToast(context, l10n.adminSetReverted, icon: Icons.undo);
                  },
          ),
          AdminButton(
            label: l10n.commonSave,
            icon: Icons.save_outlined,
            kind: AdminButtonKind.primary,
            tooltip: isAdmin ? null : l10n.adminSetAdminOnly,
            onPressed: isAdmin && dirty && value != null ? () => _save(context, ref, value) : null,
          ),
        ],
      ),
    );
  }
}

/// Ce que changerait le seuil saisi : posts masqués tout de suite, etc.
class _ImpactCard extends ConsumerWidget {
  const _ImpactCard({required this.saved});
  final int saved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final raw = ref.watch(thresholdDraftProvider);
    final value = raw == null ? saved : parseThreshold(raw);
    final groups = ref.watch(reportGroupsProvider).value ?? const <ReportGroup>[];
    final posts = ref.watch(adminPostsByIdProvider);
    final pending = ref.watch(pendingSuggestionsCountProvider);
    final hide = value == null ? 0 : postsReachingThreshold(groups, posts, value);
    final items = [
      if (value == 0)
        (Icons.block, l10n.adminSetImpactOff)
      else if (value != null)
        (hide > 0 ? Icons.warning_amber_rounded : Icons.check_circle_outline, hide > 0 ? l10n.adminSetImpactHide(hide) : l10n.adminSetImpactNoneHide),
      (Icons.merge_type, l10n.adminSetImpactPending(pending)),
    ];
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardHeading(icon: Icons.analytics_outlined, title: l10n.adminSetImpact),
          const SizedBox(height: 12),
          for (final (icon, text) in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18, color: context.colors.muted),
                  const SizedBox(width: 8),
                  Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Règles fixes de l'app (lecture seule) : médias, doublons, délais.
class _RulesCard extends StatelessWidget {
  const _RulesCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final rules = [
      (l10n.adminSetMaxItems, l10n.adminSetValueItems(MediaRules.maxItems)),
      (l10n.adminSetMaxVideo, l10n.adminSetValueSeconds(MediaRules.maxVideoSeconds)),
      (l10n.adminSetMaxImageMb, l10n.adminSetValueMb(MediaRules.maxImageBytes ~/ (1024 * 1024))),
      (l10n.adminSetMaxVideoMb, l10n.adminSetValueMb(MediaRules.maxVideoBytes ~/ (1024 * 1024))),
      (l10n.adminSetDupRadius, l10n.adminSetValueMeters(duplicateRadiusMeters)),
      (l10n.adminSetDelay, l10n.adminSetValueHours(moderationDelay.inHours)),
      (l10n.adminSetFarMerge, l10n.adminSetValueMeters(farMergeMeters)),
    ];
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeading(icon: Icons.rule, title: l10n.adminSetRules),
          const SizedBox(height: 4),
          Text(l10n.adminSetRulesHint, style: TextStyle(fontSize: 14, color: colors.muted)),
          const SizedBox(height: 12),
          for (var i = 0; i < rules.length; i++) ...[
            if (i > 0) Divider(height: 1, color: colors.line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(child: Text(rules[i].$1, style: const TextStyle(fontSize: 14))),
                  Text(rules[i].$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Titre d'une carte de réglages : icône colorée, titre, badge facultatif.
class _CardHeading extends StatelessWidget {
  const _CardHeading({required this.icon, required this.title, this.trailing});
  final IconData icon;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: context.primaryInk),
      const SizedBox(width: 8),
      Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
      ?trailing,
    ],
  );
}
