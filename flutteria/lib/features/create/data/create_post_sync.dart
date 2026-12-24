import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/offline/offline_providers.dart';
import '../../../core/offline/sync_service.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/repositories/media_repository.dart';
import '../../../domain/repositories/post_repository.dart';
import '../../../domain/repositories/spot_repository.dart';
import 'create_post_payload.dart';
import 'local_media_store.dart';

/// Type de l'opération dans la file d'envoi.
const createPostOpType = 'create_post';

/// Fabrique une image PNG de poster quand on n'a ni poster du serveur
/// (pas de ffmpeg) ni première image capturée (web).
typedef PosterFallback = Future<Uint8List> Function();

/// Envoie un post de la file : médias, puis spot (si nouveau), puis post.
///
/// Idempotent (OFF-04) : les UUID viennent de l'app, l'API répond 200 si le
/// spot ou le post existe déjà, et chaque média envoyé est mémorisé dans le
/// payload avec [SavePayload] pour qu'une reprise ne le renvoie pas.
class CreatePostSyncHandler {
  CreatePostSyncHandler({
    required this.media,
    required this.spots,
    required this.posts,
    required this.store,
    this.posterFallback = drawPosterPlaceholder,
  });

  final MediaRepository media;
  final SpotRepository spots;
  final PostRepository posts;
  final LocalMediaStore store;
  final PosterFallback posterFallback;

  Future<void> call(Map<String, dynamic> json, SavePayload save) async {
    var payload = CreatePostPayload.fromJson(json);

    // 1. Médias pas encore envoyés, un par un (progression sauvegardée).
    for (var i = 0; i < payload.media.length; i++) {
      final item = payload.media[i];
      if (item.uploaded != null) continue;
      final uploaded = await _upload(item);
      final items = [...payload.media]..[i] = item.withUploaded(uploaded);
      payload = payload.copyWith(media: items);
      await save(payload.toJson());
    }

    // 2. Nouveau spot (POST /spots avec l'UUID de l'app : 200 s'il existe déjà).
    final newSpot = payload.newSpot;
    if (newSpot != null && !payload.spotCreated) {
      await spots.create(newSpot);
      payload = payload.copyWith(spotCreated: true);
      await save(payload.toJson());
    }

    // 3. Le post lui-même.
    await posts.create(
      PostDraft(
        id: payload.postId,
        spotId: payload.spotId,
        media: [for (final m in payload.media) m.uploaded!],
        caption: payload.caption,
      ),
    );

    // 4. Ménage des fichiers locaux (sans bloquer en cas d'erreur).
    for (final m in payload.media) {
      try {
        await store.delete(m.ref);
        if (m.posterRef != null) await store.delete(m.posterRef!);
      } catch (_) {}
    }
  }

  Future<Media> _upload(PendingMediaItem item) async {
    final bytes = await store.read(item.ref);
    var result = await media.upload(bytes: bytes, filename: item.filename, durationSec: item.durationSec);
    // Une vidéo exige un poster (décision 12) : si le serveur n'a pas pu en
    // extraire un (pas de ffmpeg), on envoie la première image ou une image
    // de remplacement.
    if (result.isVideo && result.posterUrl == null) {
      final posterBytes = item.posterRef != null ? await store.read(item.posterRef!) : await posterFallback();
      final poster = await media.upload(bytes: posterBytes, filename: 'poster.png');
      result = result.copyWith(posterUrl: poster.url);
    }
    return result;
  }
}

/// Poster de remplacement : dégradé sombre et triangle « lecture » (540×675).
Future<Uint8List> drawPosterPlaceholder() async {
  const w = 540.0, h = 675.0;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final rect = const ui.Rect.fromLTWH(0, 0, w, h);
  canvas.drawRect(
    rect,
    ui.Paint()
      ..shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, const [ui.Color(0xFF2B2D42), ui.Color(0xFF111111)]),
  );
  final play = ui.Path()
    ..moveTo(w / 2 - 40, h / 2 - 55)
    ..lineTo(w / 2 + 60, h / 2)
    ..lineTo(w / 2 - 40, h / 2 + 55)
    ..close();
  canvas.drawPath(play, ui.Paint()..color = const ui.Color(0xCCFFFFFF));
  final image = await recorder.endRecording().toImage(w.toInt(), h.toInt());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

/// Enregistre le handler `create_post` auprès du [SyncService] et le retourne.
///
/// À lire une fois au démarrage (et par l'écran de création) pour que les
/// posts restés en file soient envoyés au retour du réseau (CONTRACTS §10).
final createPostSyncProvider = Provider<SyncService>((ref) {
  final sync = ref.watch(syncServiceProvider);
  final handler = CreatePostSyncHandler(
    media: ref.watch(mediaRepositoryProvider),
    spots: ref.watch(spotRepositoryProvider),
    posts: ref.watch(postRepositoryProvider),
    store: ref.watch(localMediaStoreProvider),
  );
  sync.registerHandler(createPostOpType, handler.call);
  return sync;
});
