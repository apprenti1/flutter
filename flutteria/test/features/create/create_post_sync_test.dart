import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/core/offline/memory_offline_queue.dart';
import 'package:flutteria/core/offline/pending_op.dart';
import 'package:flutteria/core/offline/sync_service.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/repositories/media_repository.dart';
import 'package:flutteria/domain/repositories/post_repository.dart';
import 'package:flutteria/domain/repositories/spot_repository.dart';
import 'package:flutteria/features/create/data/create_post_payload.dart';
import 'package:flutteria/features/create/data/create_post_sync.dart';
import 'package:flutteria/features/create/data/local_media_store.dart';
import 'package:mocktail/mocktail.dart';

class _MockMedia extends Mock implements MediaRepository {}

class _MockSpots extends Mock implements SpotRepository {}

class _MockPosts extends Mock implements PostRepository {}

const _newSpot = SpotDraft(
  id: 'spot-uuid',
  title: 'Belvédère',
  category: Category.viewpoint,
  location: GeoPosition(48.87, 2.36),
);

void main() {
  late _MockMedia media;
  late _MockSpots spots;
  late _MockPosts posts;
  late MemoryMediaStore store;
  late CreatePostSyncHandler handler;
  var uploads = 0;

  setUpAll(() {
    registerFallbackValue(_newSpot);
    registerFallbackValue(const PostDraft(id: 'x', spotId: 'x', media: []));
  });

  setUp(() {
    media = _MockMedia();
    spots = _MockSpots();
    posts = _MockPosts();
    store = MemoryMediaStore();
    uploads = 0;
    handler = CreatePostSyncHandler(
      media: media,
      spots: spots,
      posts: posts,
      store: store,
      posterFallback: () async => Uint8List.fromList([9]),
    );
    when(
      () => media.upload(
        bytes: any(named: 'bytes'),
        filename: any(named: 'filename'),
        durationSec: any(named: 'durationSec'),
      ),
    ).thenAnswer((inv) async {
      uploads++;
      final name = inv.namedArguments[#filename] as String;
      final isVideo = name.endsWith('.mp4');
      return Media(
        type: isVideo ? MediaType.video : MediaType.image,
        url: 'https://api/uploads/$name',
        durationSec: inv.namedArguments[#durationSec] as double?,
      );
    });
    when(() => spots.create(any())).thenAnswer((_) async => 'spot-uuid');
    when(() => posts.create(any())).thenAnswer((_) async => 'spot-uuid');
  });

  Future<Map<String, dynamic>> payload({bool newSpot = true, bool video = false}) async {
    final photo = await store.saveBytes('p0', Uint8List.fromList([1, 2]), 'a.jpg');
    final items = [
      PendingMediaItem(ref: photo, filename: 'a.jpg', isVideo: false),
      if (video)
        PendingMediaItem(
          ref: await store.saveBytes('v1', Uint8List.fromList([3]), 'b.mp4'),
          filename: 'b.mp4',
          isVideo: true,
          durationSec: 12.5,
        ),
    ];
    return CreatePostPayload(
      postId: 'post-uuid',
      spotId: 'spot-uuid',
      spotTitle: 'Belvédère',
      media: items,
      caption: 'Coucher de soleil #paris',
      newSpot: newSpot ? _newSpot : null,
    ).toJson();
  }

  test('envoie les médias, crée le spot puis le post avec les UUID de l\'app', () async {
    final saved = <Map<String, dynamic>>[];
    await handler(await payload(), (p) async => saved.add(p));

    verify(() => spots.create(_newSpot)).called(1);
    final draft = verify(() => posts.create(captureAny())).captured.single as PostDraft;
    expect(draft.id, 'post-uuid');
    expect(draft.spotId, 'spot-uuid');
    expect(draft.media.single.url, 'https://api/uploads/a.jpg');
    expect(draft.caption, 'Coucher de soleil #paris');
    // Progression sauvegardée : média envoyé, puis spot créé.
    expect(CreatePostPayload.fromJson(saved.last).spotCreated, isTrue);
    expect(CreatePostPayload.fromJson(saved.first).media.single.uploaded, isNotNull);
  });

  test('spot existant : pas de POST /spots', () async {
    await handler(await payload(newSpot: false), (_) async {});
    verifyNever(() => spots.create(any()));
    verify(() => posts.create(any())).called(1);
  });

  test('vidéo sans poster du serveur : envoi d\'un poster de remplacement (décision 12)', () async {
    await handler(await payload(newSpot: false, video: true), (_) async {});
    final draft = verify(() => posts.create(captureAny())).captured.single as PostDraft;
    final video = draft.media[1];
    expect(video.isVideo, isTrue);
    expect(video.durationSec, 12.5);
    expect(video.posterUrl, 'https://api/uploads/poster.png');
    expect(uploads, 3); // photo + vidéo + poster
  });

  test('coupure pendant le post : reprise sans renvoyer médias ni spot (idempotence)', () async {
    final queue = MemoryOfflineQueue();
    final sync = SyncService(queue, canSync: () => true)..registerHandler(createPostOpType, handler.call);
    var failOnce = true;
    when(() => posts.create(any())).thenAnswer((_) async {
      if (failOnce) {
        failOnce = false;
        throw const NetworkFailure();
      }
      return 'spot-uuid';
    });

    await queue.put(
      PendingOp(id: 'post-uuid', type: createPostOpType, payload: await payload(), createdAt: DateTime(2026)),
    );
    await sync.flush();

    final pending = (await queue.all()).single;
    expect(pending.status, PendingOpStatus.pending); // réseau : sera retentée
    expect(pending.attempts, 1);
    expect(CreatePostPayload.fromJson(pending.payload).spotCreated, isTrue);

    await sync.flush();
    expect(await queue.all(), isEmpty);
    expect(uploads, 1); // la photo n'a été envoyée qu'une fois
    verify(() => spots.create(any())).called(1);
    verify(() => posts.create(any())).called(2);
  });

  test('refus du serveur (422) : opération en échec, plus retentée', () async {
    final queue = MemoryOfflineQueue();
    final sync = SyncService(queue, canSync: () => true)..registerHandler(createPostOpType, handler.call);
    when(() => posts.create(any())).thenThrow(const ValidationFailure('Légende trop longue'));
    await queue.put(PendingOp(id: 'p', type: createPostOpType, payload: await payload(), createdAt: DateTime(2026)));
    await sync.flush();
    final op = (await queue.all()).single;
    expect(op.isFailed, isTrue);
    expect(op.lastError, contains('Légende trop longue'));
  });

  test('média local perdu (page web rechargée) : échec définitif', () async {
    final json = await payload();
    await expectLater(
      CreatePostSyncHandler(media: media, spots: spots, posts: posts, store: MemoryMediaStore())(json, (_) async {}),
      throwsStateError,
    );
  });
}
