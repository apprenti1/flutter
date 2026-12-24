// Tiroir d'édition complète d'un spot (BO-07, SPOT-21) : validation en temps
// réel, tags, carte pour déplacer l'épingle, zone de danger (fusion,
// suppression). Seuls les champs modifiés sont envoyés à l'API.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/errors/field_error_message.dart';
import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/router/routes.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../core/widgets/category_chip.dart';
import '../../../../../core/widgets/network_media.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../../domain/admin_rules.dart';
import '../../providers/admin_actions.dart';
import '../../providers/admin_filters.dart';
import '../../providers/admin_providers.dart';
import '../../providers/spot_edit.dart';
import '../admin_openers.dart';
import '../common/admin_feedback.dart';
import '../common/admin_fields.dart';
import '../common/admin_format.dart';
import '../common/admin_ui.dart';
import 'spot_edit_map.dart';

class SpotEditorDrawer extends ConsumerWidget {
  const SpotEditorDrawer({super.key, required this.spotId});
  final String spotId;

  Future<void> _confirmDiscard(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showAdminConfirm(
      context,
      title: l10n.adminEditDiscardTitle,
      body: l10n.adminEditDiscardBody,
      icon: Icons.error_outline,
      destructive: true,
      confirmLabel: l10n.adminEditDiscard,
    );
    if (ok != null && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final edit = ref.watch(spotEditProvider(spotId));
    final spot = ref.watch(spotsByIdProvider)[spotId];
    if (edit == null || spot == null || spot.isMerged) {
      return Column(
        children: [
          AdminLayerHeader(title: l10n.adminEditTitle, icon: Icons.place_outlined),
          AdminEmpty(icon: Icons.delete_outline, title: l10n.adminEditGone),
        ],
      );
    }
    // Modifications non enregistrées : on demande avant de fermer.
    return PopScope(
      canPop: !edit.dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard(context);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminLayerHeader(title: l10n.adminEditTitle, subtitle: '${spot.title} · ${spot.id}', icon: Icons.edit_outlined),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _SpotSummary(spot: spot),
                const SizedBox(height: 20),
                _EditorFields(spotId: spotId, initial: edit.orig),
                const SizedBox(height: 20),
                _LocationSection(spotId: spotId),
                const SizedBox(height: 20),
                _DangerZone(spot: spot),
              ],
            ),
          ),
          _EditorFooter(spotId: spotId),
        ],
      ),
    );
  }
}

class _SpotSummary extends ConsumerWidget {
  const _SpotSummary({required this.spot});
  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final creator = userOrUnknown(context, ref.watch(adminUsersByIdProvider), spot.authorId);
    final groups = ref.watch(reportGroupsProvider).value ?? const <ReportGroup>[];
    final open = groups.where((g) => g.key == groupKey(ReportTargetType.spot, spot.id)).firstOrNull?.openCount ?? 0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: NetworkMedia(url: spot.coverUrl, width: 56, height: 56, fallbackIcon: categoryIcon(spot.category)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(l10n.adminEditCreatedBy(creator.displayName, adminDate(context, spot.createdAt)), style: TextStyle(fontSize: 12, color: colors.muted)),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('★ ${spot.ratingAverage.toStringAsFixed(1)} (${spot.ratingCount})', style: const TextStyle(fontSize: 14)),
                  Text(l10n.adminPostsCount(spot.postCount), style: const TextStyle(fontSize: 14)),
                  if (open > 0) ToneChip(label: l10n.adminRepOpenCount(open), tone: Tone.danger, icon: Icons.flag),
                ],
              ),
            ],
          ),
          AdminButton(
            label: l10n.adminEditViewPosts,
            icon: Icons.photo_library_outlined,
            onPressed: () {
              // Table des posts filtrée sur le nom du spot.
              ref.read(tableQueryProvider('posts').notifier).setQuery(spot.title);
              Navigator.of(context).maybePop();
              context.go(Routes.adminPosts);
            },
          ),
        ],
      ),
    );
  }
}

/// Champs texte : contrôleurs locaux, brouillon dans [spotEditProvider].
class _EditorFields extends ConsumerStatefulWidget {
  const _EditorFields({required this.spotId, required this.initial});
  final String spotId;
  final SpotDraft initial;

  @override
  ConsumerState<_EditorFields> createState() => _EditorFieldsState();
}

class _EditorFieldsState extends ConsumerState<_EditorFields> {
  late final _title = TextEditingController(text: widget.initial.title);
  late final _address = TextEditingController(text: widget.initial.address);
  late final _description = TextEditingController(text: widget.initial.description);

  @override
  void dispose() {
    _title.dispose();
    _address.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final edit = ref.watch(spotEditProvider(widget.spotId))!;
    final notifier = ref.read(spotEditProvider(widget.spotId).notifier);
    final spots = ref.watch(allSpotsProvider).value ?? const <Spot>[];
    final name = edit.draft.title.trim().toLowerCase();
    final duplicate = spots.any((s) => s.id != widget.spotId && s.title.trim().toLowerCase() == name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        _Labeled(
          label: l10n.adminFieldTitle,
          extra: '${edit.draft.title.trim().length}/80',
          child: TextField(
            controller: _title,
            autofocus: true,
            onChanged: notifier.setTitle,
            decoration: adminInputDecoration(
              context,
              errorText: fieldErrorMessage(l10n, edit.titleError),
              helperText: duplicate ? l10n.adminWarnNameDup : l10n.adminEditNameHelp,
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, c) {
            final category = _Labeled(
              label: l10n.adminFieldCategory,
              child: AdminDropdown<Category>(
                value: edit.draft.category,
                label: l10n.adminFieldCategory,
                items: [for (final cat in Category.values) (cat, categoryLabel(l10n, cat))],
                onChanged: notifier.setCategory,
              ),
            );
            final address = _Labeled(
              label: l10n.adminFieldAddress,
              child: TextField(
                controller: _address,
                onChanged: notifier.setAddress,
                decoration: adminInputDecoration(context, errorText: fieldErrorMessage(l10n, edit.addressError)),
              ),
            );
            return c.maxWidth >= 480
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Expanded(child: category), const SizedBox(width: 16), Expanded(child: address)],
                  )
                : Column(children: [category, const SizedBox(height: 16), address]);
          },
        ),
        _Labeled(
          label: l10n.adminFieldDescription,
          extra: '${edit.draft.description.length}/2000',
          child: TextField(
            controller: _description,
            minLines: 3,
            maxLines: 6,
            onChanged: notifier.setDescription,
            decoration: adminInputDecoration(context, errorText: fieldErrorMessage(l10n, edit.descriptionError)),
          ),
        ),
        _TagsField(spotId: widget.spotId),
      ],
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.child, this.extra, this.trailing});
  final String label;
  final Widget child;
  final String? extra;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
          if (extra != null) Text(extra!, style: TextStyle(fontSize: 12, color: context.colors.muted)),
          ?trailing,
        ],
      ),
      const SizedBox(height: 4),
      child,
    ],
  );
}

/// Tags en pastilles ; Entrée ou virgule pour ajouter.
class _TagsField extends ConsumerStatefulWidget {
  const _TagsField({required this.spotId});
  final String spotId;

  @override
  ConsumerState<_TagsField> createState() => _TagsFieldState();
}

class _TagsFieldState extends ConsumerState<_TagsField> {
  final _input = TextEditingController();
  TagError? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    final error = ref.read(spotEditProvider(widget.spotId).notifier).addTag(_input.text.replaceAll(',', ''));
    setState(() => _error = error);
    if (error == null) _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tags = ref.watch(spotEditProvider(widget.spotId).select((e) => e!.draft.tags));
    final notifier = ref.read(spotEditProvider(widget.spotId).notifier);
    final message = switch (_error) {
      TagError.invalid => l10n.adminErrTag,
      TagError.duplicate => l10n.adminErrTagDup,
      TagError.tooMany => l10n.errorTooManyTags(10),
      null => l10n.adminEditTagsHelp,
    };
    return _Labeled(
      label: l10n.adminFieldTags,
      extra: '${tags.length}/10',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in tags)
                InputChip(
                  label: Text('#$t', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  deleteButtonTooltipMessage: l10n.adminEditRemoveTag(t),
                  onDeleted: () => notifier.removeTag(t),
                ),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _input,
            onSubmitted: (_) => _add(),
            onChanged: (v) {
              if (v.contains(',')) _add();
            },
            decoration: adminInputDecoration(context, hint: l10n.adminEditTagPlaceholder),
          ),
          const SizedBox(height: 4),
          Text(message, style: TextStyle(fontSize: 12, color: _error == null ? colors.muted : colors.like)),
        ],
      ),
    );
  }
}

/// Carte, coordonnées, déplacement et spots trop proches (SPOT-24).
class _LocationSection extends ConsumerWidget {
  const _LocationSection({required this.spotId});
  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final edit = ref.watch(spotEditProvider(spotId))!;
    final notifier = ref.read(spotEditProvider(spotId).notifier);
    final spots = ref.watch(allSpotsProvider).value ?? const <Spot>[];
    final p = edit.draft.location;
    final moved = edit.movedMeters;
    final near = spotsNear(p, spots, excludeId: spotId);
    return _Labeled(
      label: l10n.adminFieldLocation,
      trailing: TextButton(
        onPressed: moved > 0 ? notifier.resetPosition : null,
        child: Text(l10n.adminEditResetPos, style: const TextStyle(fontSize: 12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SpotEditMap(spotId: spotId, location: p, neighbours: spots, onMove: notifier.moveTo),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(l10n.adminEditMapHelp, style: TextStyle(fontSize: 12, color: colors.muted)),
              Text(
                '${p.lat.toStringAsFixed(5)}, ${p.lng.toStringAsFixed(5)} · ${moved > 0 ? l10n.adminEditMoved(moved) : l10n.adminEditNotMoved}',
                style: TextStyle(fontSize: 12, fontFamily: 'monospace', color: colors.muted),
              ),
            ],
          ),
          for (final (s, m) in near)
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: colors.star.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.adminWarnNear(s.title, m), style: const TextStyle(fontSize: 12))),
                  TextButton(
                    onPressed: () => openMergeDialog(context, spotId, targetId: s.id),
                    child: Text(l10n.adminActMerge, style: TextStyle(fontSize: 12, color: context.primaryInk)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DangerZone extends ConsumerWidget {
  const _DangerZone({required this.spot});
  final Spot spot;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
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
    final navigator = Navigator.of(context);
    final done = await runAdminAction(
      context,
      () => ref.read(adminActionsProvider).deleteSpot(spot.id),
      success: () => l10n.adminDelDone(spot.title),
      icon: Icons.delete_outline,
    );
    if (done) navigator.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    Widget row(String help, Widget button) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(help, style: TextStyle(fontSize: 14, color: colors.muted))),
          const SizedBox(width: 12),
          button,
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: colors.like.withValues(alpha: 0.4))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.adminEditDanger, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: colors.like)),
          const SizedBox(height: 6),
          row(l10n.adminEditMergeHelp, AdminButton(label: l10n.adminActMerge, icon: Icons.merge, onPressed: () => openMergeDialog(context, spot.id))),
          Divider(color: colors.line),
          row(
            l10n.adminEditDeleteHelp,
            AdminButton(label: l10n.commonDelete, icon: Icons.delete_outline, kind: AdminButtonKind.danger, onPressed: () => _delete(context, ref)),
          ),
        ],
      ),
    );
  }
}

class _EditorFooter extends ConsumerWidget {
  const _EditorFooter({required this.spotId});
  final String spotId;

  Future<void> _save(BuildContext context, WidgetRef ref, SpotEdit edit) async {
    final l10n = context.l10n;
    final changes = edit.changes;
    final name = edit.draft.title.trim();
    final navigator = Navigator.of(context);
    final ok = await runAdminAction(
      context,
      () => ref.read(adminActionsProvider).updateSpot(spotId, changes),
      success: () => '${l10n.adminEditSaved(name)} · ${l10n.adminEditDirty(changes.length)}',
      icon: Icons.save_outlined,
    );
    if (!ok) return;
    ref.read(spotEditProvider(spotId).notifier).markSaved();
    navigator.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final edit = ref.watch(spotEditProvider(spotId))!;
    final n = edit.changes.length;
    final status = !edit.valid
        ? Text(l10n.adminEditInvalid, style: TextStyle(color: colors.like, fontSize: 14))
        : n > 0
            ? Text(l10n.adminEditDirty(n), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))
            : Text(l10n.adminEditClean, style: TextStyle(color: colors.muted, fontSize: 14));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(color: colors.surface, border: Border(top: BorderSide(color: colors.line))),
      child: Row(
        children: [
          Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 150), child: KeyedSubtree(key: ValueKey('$n${edit.valid}'), child: status))),
          AdminButton(label: l10n.commonCancel, onPressed: () => Navigator.of(context).maybePop()),
          const SizedBox(width: 8),
          AdminButton(
            label: l10n.commonSave,
            icon: Icons.save_outlined,
            kind: AdminButtonKind.primary,
            onPressed: edit.valid && n > 0 ? () => _save(context, ref, edit) : null,
          ),
        ],
      ),
    );
  }
}
