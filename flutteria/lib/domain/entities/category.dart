/// Catégorie d'un spot (6 valeurs, SPOT-05). Le nom JSON est [wire].
///
/// L'icône et le libellé traduit sont dans `core/widgets/category_chip.dart`
/// (le domaine n'importe pas Flutter).
enum Category {
  cafe('cafe'),
  viewpoint('viewpoint'),
  streetArt('street_art'),
  restaurant('restaurant'),
  park('park'),
  other('other');

  const Category(this.wire);

  /// Valeur stockée dans Firestore et envoyée à l'API.
  final String wire;

  /// Valeur inconnue → [Category.other] (lecture tolérante).
  static Category fromWire(String? value) =>
      values.firstWhere((c) => c.wire == value, orElse: () => Category.other);
}
