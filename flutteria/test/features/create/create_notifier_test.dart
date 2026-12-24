import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/location/location_providers.dart';
import 'package:flutteria/core/offline/memory_offline_queue.dart';
import 'package:flutteria/core/offline/offline_providers.dart';
import 'package:flutteria/core/offline/sync_service.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/repositories/geocode_repository.dart';
import 'package:flutteria/domain/repositories/media_repository.dart';
import 'package:flutteria/domain/repositories/post_repository.dart';
import 'package:flutteria/domain/repositories/spot_repository.dart';
import 'package:flutteria/features/create/data/local_media_store.dart';
import 'package:flutteria/features/create/data/media_device.dart';
import 'package:flutteria/features/create/presentation/providers/create_providers.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

import '../../domain/fixtures.dart';

/// Faux appareil : durées de vidéo connues d'avance, images de 800 × 1000.
class FakeDevice implements MediaDevice {
  final durations = <String, Duration?>{};
  List<XFile> gallery = [];

  @override
  Future<XFile?> takePhoto() async => photo('camera.jpg');
  @override
  Future<XFile?> recordVideo() async => null; // l'utilisateur annule
  @override
  Future<List<XFile>> pickFromGallery() async => gallery;
  @override
  Future<Duration?> videoDuration(XFile file) async => durations[file.name];
  @override
  Future<(int, int)?> imageSize(Uint8List bytes) async => (800, 1000);
}

XFile photo(String name, {int size = 10}) =>
    XFile.fromData(Uint8List(size), name: name, path: name, mimeType: 'image/jpeg');
XFile video(String name, {int size = 10}) =>
    XFile.fromData(Uint8List(size), name: name, path: name, mimeType: 'video/mp4');

class _MockGeocode extends Mock implements GeocodeRepository {}

class _MockMedia extends Mock implements MediaRepository {}

class _MockSpots extends Mock implements SpotRepository {}

class _MockPosts extends Mock implements PostRepository {}

void main() {
  late FakeDevice device;
  late ProviderContainer container;
  late _MockMedia media;
  late _MockSpots spotsRepo;
  late _MockPosts postsRepo;
  var online = true;
  final near = spotAt('near', 48.8677, 2.3636).copyWith(title: 'Place de la République');

  setUpAll(() {
    registerFallbackValue(const GeoPosition(0, 0));
    registerFallbackValue(const SpotDraft(id: 'x', title: 'x', category: Category.other, location: GeoPosition(0, 0)));
    registerFallbackValue(const PostDraft(id: 'x', spotId: 'x', media: []));
  });

  setUp(() {
    device = FakeDevice();
    media = _MockMedia();
    spotsRepo = _MockSpots();
    postsRepo = _MockPosts();
    online = true;
    final geocode = _MockGeocode();
    when(() => geocode.reverse(any(), lang: any(named: 'lang')))
        .thenAnswer((_) async => const Place(label: 'Place de la République, Paris', lat: 48.8674, lng: 2.3636));
    when(
      () => media.upload(
        bytes: any(named: 'bytes'),
        filename: any(named: 'filename'),
        durationSec: any(named: 'durationSec'),
      ),
    ).thenAnswer((inv) async => Media(type: MediaType.image, url: 'https://api/${inv.namedArguments[#filename]}'));
    when(() => spotsRepo.create(any())).thenAnswer((_) async => 'id');
    when(() => postsRepo.create(any())).thenAnswer((_) async => 'id');
    container = ProviderContainer(
      overrides: [
        mediaDeviceProvider.overrideWithValue(device),
        allSpotsProvider.overrideWithValue(AsyncData([near])),
        spotsByIdProvider.overrideWithValue({'near': near}),
        geocodeRepositoryProvider.overrideWithValue(geocode),
        currentLocationProvider.overrideWith((ref) async => const UserLocation(republique, isFallback: false)),
        mediaRepositoryProvider.overrideWithValue(media),
        spotRepositoryProvider.overrideWithValue(spotsRepo),
        postRepositoryProvider.overrideWithValue(postsRepo),
        localMediaStoreProvider.overrideWithValue(MemoryMediaStore()),
        offlineQueueProvider.overrideWithValue(MemoryOfflineQueue()),
        isOnlineProvider.overrideWith((ref) => online),
        // Sans le vidage différé de 2 s du vrai provider (il survivrait au test).
        syncServiceProvider.overrideWith((ref) => SyncService(ref.watch(offlineQueueProvider), canSync: () => online)),
      ],
    );
    // Garde le Notifier (autoDispose) en vie pendant le test.
    container.listen(createPostProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  CreatePostNotifier notifier() => container.read(createPostProvider.notifier);
  CreateState state() => container.read(createPostProvider);

  group('médias (MEDIA_RULES)', () {
    test('photo de la caméra ajoutée et sélectionnée, avec sa taille', () async {
      await notifier().takePhoto();
      expect(state().media.single.file.name, 'camera.jpg');
      expect(state().media.single.width, 800);
      expect(state().mediaIssue, isNull);
    });

    test('vidéo ≤ 60 s acceptée, > 60 s refusée avec sa durée, illisible refusée', () async {
      device.durations['ok.mp4'] = const Duration(seconds: 60);
      device.durations['long.mp4'] = const Duration(seconds: 61);
      await notifier().addFiles([video('ok.mp4')]);
      expect(state().media.single.isVideo, isTrue);
      await notifier().addFiles([video('long.mp4')]);
      expect(state().media, hasLength(1));
      expect(state().mediaIssue?.code, MediaIssueCode.videoTooLong);
      expect(state().mediaIssue?.duration, const Duration(seconds: 61));
      await notifier().addFiles([video('broken.mp4')]);
      expect(state().mediaIssue?.code, MediaIssueCode.unreadable);
    });

    test('taille : photo ≤ 5 Mo, vidéo ≤ 50 Mo', () async {
      await notifier().addFiles([photo('big.jpg', size: 5 * 1024 * 1024 + 1)]);
      expect(state().mediaIssue?.code, MediaIssueCode.imageTooLarge);
      device.durations['big.mp4'] = const Duration(seconds: 5);
      await notifier().addFiles([video('big.mp4', size: 50 * 1024 * 1024 + 1)]);
      expect(state().mediaIssue?.code, MediaIssueCode.videoTooLarge);
      expect(state().media, isEmpty);
    });

    test('10 médias au plus (MEDIA-07)', () async {
      device.gallery = [for (var i = 0; i < 12; i++) photo('p$i.jpg')];
      await notifier().pickFromGallery();
      expect(state().media, hasLength(10));
      expect(state().mediaIssue?.code, MediaIssueCode.tooMany);
      await notifier().takePhoto();
      expect(state().media, hasLength(10));
    });

    test('ordre : flèches et glisser-déposer, suppression', () async {
      await notifier().addFiles([photo('a.jpg'), photo('b.jpg'), photo('c.jpg')]);
      String names() => state().media.map((m) => m.file.name[0]).join();
      notifier().selectMedia(0);
      notifier().moveActive(1);
      expect(names(), 'bac');
      expect(state().activeIndex, 1);
      notifier().reorder(2, 0);
      expect(names(), 'cba');
      notifier().removeMedia(0);
      expect(names(), 'ba');
    });
  });

  test('annotation : traits, annuler, effacer', () async {
    await notifier().takePhoto();
    notifier().startStroke(const Offset(0.1, 0.1), 0xFFFF0000);
    notifier().extendStroke(const Offset(0.2, 0.2));
    notifier().startStroke(const Offset(0.5, 0.5), 0xFF0000FF);
    expect(state().activeMedia!.strokes, hasLength(2));
    expect(state().activeMedia!.strokes.first.points, hasLength(2));
    notifier().setAnnotated(state().activeMedia!.id, Uint8List(3));
    notifier().undoStroke();
    expect(state().activeMedia!.strokes, hasLength(1));
    notifier().clearStrokes();
    expect(state().activeMedia!.strokes, isEmpty);
    expect(state().activeMedia!.annotatedBytes, isNull);
  });

  group('étape 3', () {
    test('nouveau spot : tags normalisés, doublon et maximum refusés', () {
      notifier().startNewSpot();
      notifier().addTag('#RoofTop');
      notifier().addTag('rooftop');
      expect(state().newSpot.tags, ['rooftop']);
      expect(state().newSpot.tagIssue, TagIssue.duplicate);
      for (var i = 0; i < 12; i++) {
        notifier().addTag('t$i');
      }
      expect(state().newSpot.tags, hasLength(10));
      expect(state().newSpot.tagIssue, TagIssue.tooMany);
      notifier().removeTag('rooftop');
      expect(state().newSpot.tags, hasLength(9));
    });

    test('GPS + géocodage inverse, puis doublon à moins de 50 m → « Utiliser ce spot »', () async {
      notifier().startNewSpot();
      await notifier().useGps();
      final location = state().newSpot.location!;
      expect(location.fromGps, isTrue);
      expect(location.label, 'Place de la République, Paris');
      expect(container.read(duplicatesProvider).single.spot.id, 'near');
      expect(container.read(newSpotIssuesProvider), contains(NewSpotIssue.duplicate));
      notifier().useDuplicate('near');
      expect(state().spotMode, SpotMode.existing);
      expect(state().selectedSpotId, 'near');
    });

    test('« Suivant » invalide affiche toutes les erreurs ; valide passe à l\'étape 4', () async {
      await notifier().takePhoto();
      notifier().next();
      notifier().next();
      expect(state().step, 3);
      notifier().startNewSpot();
      expect(notifier().next(), isFalse);
      expect(state().triedNext, isTrue);
      notifier().setTitle('Belvédère du canal');
      notifier().setCategory(Category.viewpoint);
      notifier().pickAddress(const Place(label: 'Quai de Valmy', lat: 48.8722, lng: 2.3650));
      expect(container.read(newSpotIssuesProvider), isEmpty);
      expect(notifier().next(), isTrue);
      expect(state().step, 4);
    });

    test('recherche d\'adresse « debouncée » (350 ms)', () async {
      notifier().startNewSpot();
      notifier().setAddressQuery('qu');
      notifier().setAddressQuery('quai');
      expect(state().newSpot.addressQuery, 'quai');
      expect(state().newSpot.addressSearch, '');
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(state().newSpot.addressSearch, 'quai');
    });
  });

  group('publication', () {
    Future<void> fill() async {
      await notifier().takePhoto();
      notifier().pickSpot('near');
      notifier().setCaption('  Golden hour #paris  ');
    }

    test('en ligne : envoyé tout de suite, UUID générés par l\'app', () async {
      await fill();
      final outcome = await notifier().publish();
      expect(outcome, isA<PublishedOnline>());
      final online = outcome! as PublishedOnline;
      expect(online.spotId, 'near');
      expect(online.spotTitle, 'Place de la République');
      final draft = verify(() => postsRepo.create(captureAny())).captured.single as PostDraft;
      expect(draft.id, online.postId);
      expect(draft.id, hasLength(36)); // UUID v4
      expect(draft.caption, 'Golden hour #paris');
      verifyNever(() => spotsRepo.create(any()));
    });

    test('hors ligne : mis en file, rien n\'est envoyé', () async {
      online = false;
      container.invalidate(isOnlineProvider);
      await fill();
      final outcome = await notifier().publish();
      expect(outcome, isA<PublishedOffline>());
      verifyNever(() => postsRepo.create(any()));
      final ops = await container.read(offlineQueueProvider).all();
      expect(ops.single.id, (outcome! as PublishedOffline).postId);
    });

    test('nouveau spot : POST /spots avec l\'UUID puis le post sur ce spot', () async {
      await notifier().takePhoto();
      notifier().startNewSpot();
      notifier().setTitle('Belvédère du canal');
      notifier().setCategory(Category.viewpoint);
      notifier().pickAddress(const Place(label: 'Quai de Valmy', lat: 48.8722, lng: 2.3650));
      final outcome = await notifier().publish() as PublishedOnline;
      final spot = verify(() => spotsRepo.create(captureAny())).captured.single as SpotDraft;
      expect(spot.id, outcome.spotId);
      expect(spot.address, 'Quai de Valmy');
      final post = verify(() => postsRepo.create(captureAny())).captured.single as PostDraft;
      expect(post.spotId, spot.id);
    });

    test('formulaire incomplet : rien n\'est publié', () async {
      expect(await notifier().publish(), isNull);
      verifyNever(() => postsRepo.create(any()));
    });
  });
}
