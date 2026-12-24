import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/usecases/usecases.dart';
import 'package:flutteria/features/spot/presentation/providers/spot_edit_controller.dart';

const spot = Spot(
  id: 's3',
  title: 'Rue Dénoyez',
  category: Category.streetArt,
  address: 'Rue Dénoyez, 75020 Paris',
  location: GeoPosition(48.8722, 2.377),
  tags: ['graffiti', 'belleville'],
  description: 'La rue la plus colorée',
  authorId: 'yanis',
);

void main() {
  final base = SpotEditDraft.fromSpot(spot);

  test('aucun changement : diff vide', () {
    expect(spotChanges(spot, base), isEmpty);
    // Espaces autour du titre et tags réécrits autrement : toujours rien.
    expect(spotChanges(spot, base.copyWith(title: '  Rue Dénoyez ', tagsText: 'Graffiti,  #belleville')), isEmpty);
  });

  test('diff champ par champ et corps JSON de l\'API', () {
    final draft = base.copyWith(
      category: Category.restaurant,
      tagsText: 'graffiti',
      location: const GeoPosition(48.873, 2.378),
    );
    final changes = spotChanges(spot, draft);
    expect(changes.map((c) => c.field), [SpotField.category, SpotField.location, SpotField.tags]);
    expect(changes.first.from, Category.streetArt);
    expect(changesToJson(changes), {
      'category': 'restaurant',
      'location': {'lat': 48.873, 'lng': 2.378},
      'tags': ['graffiti'],
    });
  });

  test('validation : titre trop court, raison obligatoire pour une proposition', () {
    final errors = validateDraft(base.copyWith(title: 'ab'), isProposal: true);
    expect(errors.title, const FieldError(FieldErrorCode.tooShort, 3));
    expect(errors.reason, const FieldError(FieldErrorCode.required));
    expect(errors.isValid, isFalse);
    expect(validateDraft(base, isProposal: false).isValid, isTrue);
    expect(validateDraft(base.copyWith(reason: 'entrée dans la cour'), isProposal: true).isValid, isTrue);
  });
}
