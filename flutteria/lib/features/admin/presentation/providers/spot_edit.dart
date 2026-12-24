// Brouillon de la fiche d'édition d'un spot (BO-07) : version d'origine et
// version modifiée. La validation se recalcule à chaque frappe.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';
import '../../domain/admin_rules.dart';

class SpotEdit {
  const SpotEdit({required this.orig, required this.draft});

  final SpotDraft orig;
  final SpotDraft draft;

  Map<String, dynamic> get changes => spotChanges(orig, draft);
  bool get dirty => changes.isNotEmpty;

  FieldError? get titleError => SpotValidators.title(draft.title.trim());
  FieldError? get addressError => SpotValidators.address(draft.address.trim());
  FieldError? get descriptionError => SpotValidators.description(draft.description);
  FieldError? get tagsError => SpotValidators.tags(draft.tags);
  bool get valid => titleError == null && addressError == null && descriptionError == null && tagsError == null;

  int get movedMeters => metersBetween(orig.location, draft.location);

  SpotEdit copyWith(SpotDraft Function(SpotDraft d) change) => SpotEdit(orig: orig, draft: change(draft));
}

SpotDraft _with(
  SpotDraft d, {
  String? title,
  String? description,
  Category? category,
  String? address,
  GeoPosition? location,
  List<String>? tags,
}) => SpotDraft(
  id: d.id,
  title: title ?? d.title,
  description: description ?? d.description,
  category: category ?? d.category,
  address: address ?? d.address,
  location: location ?? d.location,
  tags: tags ?? d.tags,
);

class SpotEditNotifier extends Notifier<SpotEdit?> {
  SpotEditNotifier(this.spotId);

  final String spotId;

  @override
  SpotEdit? build() {
    // Lu une seule fois : la fiche ne se réinitialise pas pendant la saisie.
    final spot = ref.read(spotsByIdProvider)[spotId];
    if (spot == null) return null;
    final d = draftOf(spot);
    return SpotEdit(orig: d, draft: d);
  }

  void _update(SpotDraft Function(SpotDraft d) change) {
    final s = state;
    if (s != null) state = s.copyWith(change);
  }

  void setTitle(String v) => _update((d) => _with(d, title: v));
  void setDescription(String v) => _update((d) => _with(d, description: v));
  void setAddress(String v) => _update((d) => _with(d, address: v));
  void setCategory(Category v) => _update((d) => _with(d, category: v));
  void moveTo(GeoPosition p) => _update((d) => _with(d, location: GeoPosition(_round(p.lat), _round(p.lng))));
  void resetPosition() => _update((d) => _with(d, location: state!.orig.location));
  void removeTag(String tag) => _update((d) => _with(d, tags: [...d.tags]..remove(tag)));

  /// Ajoute un tag ; renvoie un message d'erreur traduisible (code) ou null.
  TagError? addTag(String raw) {
    final s = state;
    if (s == null) return null;
    final tag = raw.trim().toLowerCase().replaceFirst(RegExp(r'^#'), '').replaceAll(RegExp(r'\s+'), '-');
    if (tag.isEmpty) return null;
    if (!RegExp(r'^[\p{L}\p{N}_-]{2,30}$', unicode: true).hasMatch(tag)) return TagError.invalid;
    if (s.draft.tags.contains(tag)) return TagError.duplicate;
    if (s.draft.tags.length >= 10) return TagError.tooMany;
    _update((d) => _with(d, tags: [...d.tags, tag]));
    return null;
  }

  /// Après enregistrement : la version enregistrée devient l'origine.
  void markSaved() {
    final s = state;
    if (s != null) state = SpotEdit(orig: s.draft, draft: s.draft);
  }

  static double _round(double v) => (v * 1e6).round() / 1e6;
}

enum TagError { invalid, duplicate, tooMany }

final spotEditProvider = NotifierProvider.autoDispose.family<SpotEditNotifier, SpotEdit?, String>(SpotEditNotifier.new);
