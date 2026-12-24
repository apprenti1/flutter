import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';

/// Champs modifiables d'un spot (SPOT-21), dans l'ordre du formulaire.
enum SpotField { title, category, address, location, tags, description }

/// Brouillon du formulaire « Modifier » / « Proposer une modification ».
class SpotEditDraft {
  const SpotEditDraft({
    required this.title,
    required this.category,
    required this.address,
    required this.location,
    required this.tagsText,
    required this.description,
    this.reason = '',
  });

  factory SpotEditDraft.fromSpot(Spot spot) => SpotEditDraft(
    title: spot.title,
    category: spot.category,
    address: spot.address,
    location: spot.location,
    tagsText: spot.tags.join(', '),
    description: spot.description,
  );

  final String title;
  final Category category;
  final String address;
  final GeoPosition location;

  /// Tags tels que saisis (« graffiti, belleville »), normalisés au calcul du diff.
  final String tagsText;
  final String description;

  /// Raison, obligatoire pour une proposition (MOD-01).
  final String reason;

  List<String> get tags => SpotValidators.normalizeTags(tagsText.split(','));

  SpotEditDraft copyWith({
    String? title,
    Category? category,
    String? address,
    GeoPosition? location,
    String? tagsText,
    String? description,
    String? reason,
  }) => SpotEditDraft(
    title: title ?? this.title,
    category: category ?? this.category,
    address: address ?? this.address,
    location: location ?? this.location,
    tagsText: tagsText ?? this.tagsText,
    description: description ?? this.description,
    reason: reason ?? this.reason,
  );
}

/// Un champ changé : ancienne et nouvelle valeur (pour le diff affiché).
class SpotFieldChange {
  const SpotFieldChange(this.field, this.from, this.to);
  final SpotField field;
  final Object from;
  final Object to;
}

/// Diff champ par champ entre le spot et le brouillon (règle pure, testée).
List<SpotFieldChange> spotChanges(Spot spot, SpotEditDraft d) {
  final changes = <SpotFieldChange>[];
  void check(SpotField field, Object before, Object after) {
    if (before.toString() != after.toString()) changes.add(SpotFieldChange(field, before, after));
  }

  check(SpotField.title, spot.title, d.title.trim());
  check(SpotField.category, spot.category, d.category);
  check(SpotField.address, spot.address, d.address.trim());
  // Comparaison au 1/100 000e de degré (≈ 1 m), comme l'affichage.
  final moved = (spot.location.lat - d.location.lat).abs() > 0.000005 ||
      (spot.location.lng - d.location.lng).abs() > 0.000005;
  if (moved) changes.add(SpotFieldChange(SpotField.location, spot.location, d.location));
  check(SpotField.tags, spot.tags, d.tags);
  check(SpotField.description, spot.description, d.description.trim());
  return changes;
}

/// Corps JSON envoyé à l'API (`PATCH /spots/{id}` ou `changes` d'une proposition).
Map<String, dynamic> changesToJson(List<SpotFieldChange> changes) => {
  for (final c in changes)
    c.field.name: switch (c.to) {
      final Category category => category.wire,
      final GeoPosition p => p.toJson(),
      final Object other => other,
    },
};

/// Erreurs bloquantes du brouillon (validation en temps réel).
class SpotEditErrors {
  const SpotEditErrors({this.title, this.address, this.tags, this.description, this.reason});
  final FieldError? title;
  final FieldError? address;
  final FieldError? tags;
  final FieldError? description;
  final FieldError? reason;

  bool get isValid => [title, address, tags, description, reason].every((e) => e == null);
}

SpotEditErrors validateDraft(SpotEditDraft d, {required bool isProposal}) => SpotEditErrors(
  title: SpotValidators.title(d.title),
  address: SpotValidators.address(d.address),
  tags: SpotValidators.tags(d.tagsText.split(',')),
  description: SpotValidators.description(d.description),
  reason: isProposal ? TextValidators.reason(d.reason) : null,
);

/// État du brouillon pour un spot donné (la clé est le spot au moment de
/// l'ouverture du formulaire).
class SpotEditController extends Notifier<SpotEditDraft> {
  SpotEditController(this.spot);

  final Spot spot;

  @override
  SpotEditDraft build() => SpotEditDraft.fromSpot(spot);

  void update(SpotEditDraft Function(SpotEditDraft d) change) => state = change(state);

  void resetLocation() => state = state.copyWith(location: spot.location);
}

final spotEditControllerProvider =
    NotifierProvider.autoDispose.family<SpotEditController, SpotEditDraft, Spot>(SpotEditController.new);

/// Ce qui s'est passé à l'envoi : modification appliquée ou proposition envoyée.
enum SpotEditOutcome { saved, proposed }

/// Envoi du formulaire : `AsyncValue` explicite (null = rien envoyé encore,
/// loading = envoi en cours, data = succès, error = message à afficher).
class SpotEditSubmitter extends AsyncNotifier<SpotEditOutcome?> {
  @override
  Future<SpotEditOutcome?> build() async => null;

  Future<void> submit(Spot spot, SpotEditDraft draft, {required bool canEdit}) async {
    final body = changesToJson(spotChanges(spot, draft));
    if (body.isEmpty) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      if (canEdit) {
        await ref.read(spotRepositoryProvider).update(spot.id, body);
        return SpotEditOutcome.saved;
      }
      await ref.read(suggestionRepositoryProvider).submit(spot.id, body, draft.reason);
      return SpotEditOutcome.proposed;
    });
  }
}

final spotEditSubmitterProvider =
    AsyncNotifierProvider.autoDispose<SpotEditSubmitter, SpotEditOutcome?>(SpotEditSubmitter.new);
