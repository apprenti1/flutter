import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/field_error_message.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spot_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';
import '../../../map/presentation/widgets/map_pins.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../providers/spot_edit_controller.dart';

// ============================================================================
// Champs du formulaire « Modifier le spot » / « Proposer une modification ».
// Chaque champ lit seulement sa partie du brouillon (`select`) : taper dans
// le titre ne reconstruit pas la carte, et inversement.
// ============================================================================

/// Bandeau d'explication : modification directe ou proposition (MOD-01).
class SpotEditIntro extends StatelessWidget {
  const SpotEditIntro({super.key, required this.canEdit, required this.isAuthor});

  final bool canEdit;
  final bool isAuthor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final text = !canEdit
        ? l10n.spotProposeHint
        : (isAuthor ? l10n.spotEditDirectAuthor : l10n.spotEditDirectModLong);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: colors.surface2, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(canEdit ? Icons.verified_user_outlined : Icons.info_outline, size: 20, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5))),
        ],
      ),
    );
  }
}

/// Libellé de champ avec astérisque rouge et compteur facultatif.
class FieldLabel extends StatelessWidget {
  const FieldLabel({super.key, required this.label, this.required = false, this.counter});

  final String label;
  final bool required;
  final String? counter;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
          if (required) Text(' *', style: TextStyle(color: colors.like, fontWeight: FontWeight.w600)),
          const Spacer(),
          if (counter != null) Text(counter!, style: TextStyle(color: colors.muted, fontSize: 12)),
        ],
      ),
    );
  }
}

/// Champ texte relié au brouillon. Le contrôleur de saisie est un état local
/// du champ ; la valeur est recopiée dans le Notifier à chaque frappe.
class DraftTextField extends StatefulWidget {
  const DraftTextField({
    super.key,
    required this.initial,
    required this.onChanged,
    this.hint,
    this.error,
    this.maxLines = 1,
  });

  final String initial;
  final ValueChanged<String> onChanged;
  final String? hint;
  final String? error;
  final int maxLines;

  @override
  State<DraftTextField> createState() => _DraftTextFieldState();
}

class _DraftTextFieldState extends State<DraftTextField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      maxLines: widget.maxLines,
      minLines: 1,
      onChanged: widget.onChanged,
      decoration: InputDecoration(hintText: widget.hint, errorText: widget.error),
    );
  }
}

/// Nom du spot (3 à 80 caractères, validation en temps réel).
class EditTitleField extends ConsumerWidget {
  const EditTitleField({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spotEditControllerProvider(spot);
    final title = ref.watch(provider.select((d) => d.title));
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: l10n.suggestionFieldTitle, required: true, counter: '${title.trim().runes.length}/80'),
        DraftTextField(
          key: const ValueKey('edit-title'),
          initial: title,
          error: fieldErrorMessage(l10n, SpotValidators.title(title)),
          onChanged: (v) => ref.read(provider.notifier).update((d) => d.copyWith(title: v)),
        ),
      ],
    );
  }
}

/// Grille des 6 catégories (une seule active).
class EditCategoryPicker extends ConsumerWidget {
  const EditCategoryPicker({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spotEditControllerProvider(spot);
    final current = ref.watch(provider.select((d) => d.category));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: context.l10n.suggestionFieldCategory, required: true),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in Category.values)
              CategoryChip(
                category: c,
                selected: c == current,
                onTap: () => ref.read(provider.notifier).update((d) => d.copyWith(category: c)),
              ),
          ],
        ),
      ],
    );
  }
}

/// Adresse, tags et description (champs facultatifs avec bornes).
class EditTextFields extends ConsumerWidget {
  const EditTextFields({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = spotEditControllerProvider(spot);
    final notifier = ref.read(provider.notifier);
    // Trois `select` : ce bloc ne se reconstruit que si l'un de ses champs change.
    final address = ref.watch(provider.select((d) => d.address));
    final tagsText = ref.watch(provider.select((d) => d.tagsText));
    final description = ref.watch(provider.select((d) => d.description));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: l10n.suggestionFieldAddress),
        DraftTextField(
          initial: spot.address,
          error: fieldErrorMessage(l10n, SpotValidators.address(address)),
          onChanged: (v) => notifier.update((d) => d.copyWith(address: v)),
        ),
        const SizedBox(height: 16),
        FieldLabel(label: l10n.suggestionFieldTagsHint),
        DraftTextField(
          initial: spot.tags.join(', '),
          error: fieldErrorMessage(l10n, SpotValidators.tags(tagsText.split(','))),
          onChanged: (v) => notifier.update((d) => d.copyWith(tagsText: v)),
        ),
        const SizedBox(height: 16),
        FieldLabel(label: l10n.suggestionFieldDescription, counter: '${description.runes.length}/2000'),
        DraftTextField(
          initial: spot.description,
          maxLines: 4,
          error: fieldErrorMessage(l10n, SpotValidators.description(description)),
          onChanged: (v) => notifier.update((d) => d.copyWith(description: v)),
        ),
      ],
    );
  }
}

/// Position : carte où un tap (ou un appui long) déplace le repère, les
/// coordonnées, et « Remettre la position d'origine ».
class EditLocationPicker extends ConsumerWidget {
  const EditLocationPicker({super.key, required this.spot, this.height = 176});

  final Spot spot;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final provider = spotEditControllerProvider(spot);
    final location = ref.watch(provider.select((d) => d.location));
    final notifier = ref.read(provider.notifier);
    void move(LatLng p) => notifier.update((d) => d.copyWith(location: toGeo(p)));
    final coords = '${location.lat.toStringAsFixed(5)}, ${location.lng.toStringAsFixed(5)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: l10n.suggestionFieldLocation, counter: coords),
        Container(
          height: height,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.line)),
          clipBehavior: Clip.antiAlias,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: toLatLng(spot.location),
              initialZoom: 16,
              onTap: (_, p) => move(p),
              onLongPress: (_, p) => move(p),
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
            ),
            children: [
              const OsmTiles(),
              MarkerLayer(markers: [
                Marker(
                  point: toLatLng(location),
                  width: spotPinSize,
                  height: spotPinSize,
                  alignment: Alignment.topCenter,
                  child: SpotPin(spot: spot, selected: true),
                ),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(child: Text(l10n.spotEditMovePin, style: TextStyle(color: colors.muted, fontSize: 12))),
            if (location != spot.location)
              TextButton(onPressed: notifier.resetLocation, child: Text(l10n.spotEditResetLocation)),
          ],
        ),
      ],
    );
  }
}

/// Raison de la proposition (obligatoire, 500 caractères).
class EditReasonField extends ConsumerWidget {
  const EditReasonField({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = spotEditControllerProvider(spot);
    final reason = ref.watch(provider.select((d) => d.reason));
    // L'erreur « obligatoire » n'apparaît qu'une fois que l'utilisateur a tapé.
    final error = reason.isEmpty ? null : TextValidators.reason(reason);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: l10n.suggestionReason, required: true, counter: '${reason.runes.length}/500'),
        DraftTextField(
          key: const ValueKey('edit-reason'),
          initial: '',
          maxLines: 2,
          hint: l10n.suggestionReasonHint,
          error: fieldErrorMessage(l10n, error),
          onChanged: (v) => ref.read(provider.notifier).update((d) => d.copyWith(reason: v)),
        ),
      ],
    );
  }
}

/// Erreur d'envoi (400, 409, 422…) affichée sous le bouton, traduite.
class EditSubmitError extends StatelessWidget {
  const EditSubmitError({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final like = context.colors.like;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: like.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: like, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(failureMessage(context.l10n, error), style: TextStyle(color: like, fontSize: 13))),
        ],
      ),
    );
  }
}
