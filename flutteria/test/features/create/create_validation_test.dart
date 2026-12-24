import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/features/create/presentation/providers/create_providers.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/fixtures.dart';

// Spot à République (s10 est à ~10 m de la place dans les données de la maquette).
const _place = PickedLocation(position: republique, label: 'Place de la République', fromGps: true);

NewSpotForm _valid() => const NewSpotForm(title: 'Belvédère du canal', category: Category.viewpoint, location: _place);

DraftMedia _photo() => DraftMedia(
  id: 'm',
  file: XFile.fromData(Uint8List(1), name: 'a.jpg'),
  isVideo: false,
);

void main() {
  group('validateNewSpot (SPOT-03 à SPOT-08)', () {
    test('formulaire vide : nom, catégorie et position manquent', () {
      expect(validateNewSpot(const NewSpotForm(), const []), {
        NewSpotIssue.titleTooShort,
        NewSpotIssue.category,
        NewSpotIssue.location,
      });
    });

    test('nom de 3 à 80 caractères (espaces retirés, emoji = 1)', () {
      expect(validateNewSpot(_valid().copyWith(title: ' ab '), const []), contains(NewSpotIssue.titleTooShort));
      expect(validateNewSpot(_valid().copyWith(title: 'abc'), const []), isEmpty);
      expect(validateNewSpot(_valid().copyWith(title: '😀' * 80), const []), isEmpty);
      expect(validateNewSpot(_valid().copyWith(title: 'a' * 81), const []), contains(NewSpotIssue.titleTooLong));
    });

    test('description ≤ 2000', () {
      expect(validateNewSpot(_valid().copyWith(description: 'x' * 2000), const []), isEmpty);
      expect(
        validateNewSpot(_valid().copyWith(description: 'x' * 2001), const []),
        contains(NewSpotIssue.descriptionTooLong),
      );
    });

    test('anti-doublon : spot à ≤ 50 m → à traiter, sauf « autre lieu » (SPOT-24)', () {
      final near = spotAt('near', 48.8677, 2.3636); // ~33 m
      final far = spotAt('far', 48.8684, 2.3636); // ~111 m
      expect(validateNewSpot(_valid(), [far]), isEmpty);
      expect(validateNewSpot(_valid(), [near, far]), {NewSpotIssue.duplicate});
      expect(duplicatesFor(_valid(), [near, far]).map((d) => d.spot.id), ['near']);
      expect(validateNewSpot(_valid().copyWith(dupIgnored: true), [near]), isEmpty);
    });
  });

  group('canLeaveStep', () {
    test('étapes 1 et 2 : au moins un média, pas de vidéo en cours de lecture', () {
      expect(canLeaveStep(const CreateState(), 1, const []), isFalse);
      final withMedia = CreateState(media: [_photo()]);
      expect(canLeaveStep(withMedia, 1, const []), isTrue);
      expect(canLeaveStep(withMedia.copyWith(checkingVideo: true), 2, const []), isFalse);
    });

    test('étape 3 : spot existant choisi, ou nouveau spot valide', () {
      final base = CreateState(media: [_photo()]);
      expect(canLeaveStep(base, 3, const []), isFalse);
      expect(canLeaveStep(base.copyWith(spotMode: SpotMode.existing, selectedSpotId: 's1'), 3, const []), isTrue);
      expect(canLeaveStep(base.copyWith(spotMode: SpotMode.newSpot), 3, const []), isFalse);
      expect(canLeaveStep(base.copyWith(spotMode: SpotMode.newSpot, newSpot: _valid()), 3, const []), isTrue);
    });

    test('étape 4 : légende ≤ 2200 (POST-04)', () {
      final ok = CreateState(media: [_photo()], spotMode: SpotMode.existing, selectedSpotId: 's1');
      expect(canLeaveStep(ok.copyWith(caption: 'x' * 2200), 4, const []), isTrue);
      expect(canLeaveStep(ok.copyWith(caption: 'x' * 2201), 4, const []), isFalse);
      expect(captionTooLong('x' * 2201), isTrue);
    });
  });

  test('normalizeTagInput : minuscules, sans #, caractères sûrs, 30 max', () {
    expect(normalizeTagInput('  #RoofTop '), 'rooftop');
    expect(normalizeTagInput('café!'), 'café');
    expect(normalizeTagInput('street-art_2'), 'street-art_2');
    expect(normalizeTagInput('a' * 40).length, 30);
    expect(normalizeTagInput('###'), '');
  });

  group('spotChoices (POST-16)', () {
    test('sans recherche : spots à 1 km triés par distance, 10 au plus', () {
      final list = spotChoices(mockupSpots, republique, '');
      expect(list.first.spot.id, 's10');
      expect(list.length, lessThanOrEqualTo(10));
      for (var i = 1; i < list.length; i++) {
        expect(list[i].distanceKm, greaterThanOrEqualTo(list[i - 1].distanceKm));
        expect(list[i].distanceKm, lessThanOrEqualTo(1));
      }
    });

    test('aucun spot à 1 km : les plus proches quand même', () {
      final list = spotChoices(mockupSpots, const GeoPosition(45.76, 4.83), ''); // Lyon
      expect(list, hasLength(10));
    });

    test('recherche par nom ou adresse, sans accents ni casse', () {
      final spots = [
        spotAt('a', 48.87, 2.36).copyWith(title: 'Café Loustic'),
        spotAt('b', 48.86, 2.36).copyWith(title: 'Parc', address: '40 rue Chapon'),
      ];
      expect(spotChoices(spots, republique, 'cafe').map((x) => x.spot.id), ['a']);
      expect(spotChoices(spots, republique, 'CHAPON').map((x) => x.spot.id), ['b']);
      expect(spotChoices(spots, republique, 'zzz'), isEmpty);
    });
  });
}
