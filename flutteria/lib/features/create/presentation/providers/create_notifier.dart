import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show Offset;

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/location/location_providers.dart';
import '../../../../core/offline/offline_providers.dart';
import '../../../../core/offline/pending_op.dart';
import '../../../../data/providers.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../domain/usecases/usecases.dart';
import '../../data/create_post_payload.dart';
import '../../data/create_post_sync.dart';
import '../../data/local_media_store.dart';
import '../../data/media_device.dart';
import 'create_state.dart';
import 'create_validation.dart';

/// Résultat d'une publication.
sealed class PublishOutcome {
  const PublishOutcome();
}

/// Envoyé tout de suite.
class PublishedOnline extends PublishOutcome {
  const PublishedOnline({required this.postId, required this.spotId, required this.spotTitle});
  final String postId;
  final String spotId;
  final String spotTitle;
}

/// Mis en file d'envoi (hors ligne ou réseau coupé pendant l'envoi).
class PublishedOffline extends PublishOutcome {
  const PublishedOffline(this.postId);
  final String postId;
}

/// Refusé (validation, compte suspendu…) : l'assistant reste ouvert.
class PublishRejected extends PublishOutcome {
  const PublishRejected(this.error);
  final Object error;
}

/// Logique de l'assistant de création. Toutes les modifications passent par
/// ici et remplacent l'état immuable [CreateState].
class CreatePostNotifier extends Notifier<CreateState> {
  static const _uuid = Uuid();
  Timer? _addressDebounce;

  @override
  CreateState build() {
    ref.onDispose(() => _addressDebounce?.cancel());
    return const CreateState();
  }

  List<Spot> get _spots => ref.read(allSpotsProvider).value ?? const [];

  // ---------------------------------------------------------------- étapes

  /// « Publier ici » depuis une page Spot (POST-18).
  void preselectSpot(String spotId) => state = state.copyWith(spotMode: SpotMode.existing, selectedSpotId: spotId);

  bool canLeave(int step) => canLeaveStep(state, step, _spots);

  /// Passe à l'étape suivante si elle est valide. À l'étape 3, un essai
  /// invalide affiche toutes les erreurs du formulaire.
  bool next() {
    if (!canLeave(state.step)) {
      if (state.step == 3) state = state.copyWith(triedNext: true);
      return false;
    }
    if (state.step < 4) state = state.copyWith(step: state.step + 1);
    return true;
  }

  void back() {
    if (state.step > 1) state = state.copyWith(step: state.step - 1);
  }

  /// Récapitulatif de l'étape 4 → revenir à une étape précise.
  void goTo(int step) => state = state.copyWith(step: step.clamp(1, 4));

  // ---------------------------------------------------------------- médias

  Future<void> takePhoto() => _pick(() async {
    final file = await ref.read(mediaDeviceProvider).takePhoto();
    return file == null ? <XFile>[] : [file];
  });

  Future<void> recordVideo() => _pick(() async {
    final file = await ref.read(mediaDeviceProvider).recordVideo();
    return file == null ? <XFile>[] : [file];
  });
  Future<void> pickFromGallery() => _pick(ref.read(mediaDeviceProvider).pickFromGallery);

  Future<void> _pick(Future<List<XFile>> Function() picker) async {
    if (state.media.length >= MediaRules.maxItems) {
      state = state.copyWith(mediaIssue: const MediaIssue(MediaIssueCode.tooMany));
      return;
    }
    try {
      await addFiles(await picker());
    } catch (_) {
      state = state.copyWith(mediaIssue: const MediaIssue(MediaIssueCode.pickFailed));
    }
  }

  /// Ajoute des fichiers en respectant MEDIA_RULES : 10 au plus, photo ≤ 5 Mo,
  /// vidéo ≤ 50 Mo et ≤ 60 s (durée lue avec video_player).
  Future<void> addFiles(List<XFile> files) async {
    if (files.isEmpty) return;
    final device = ref.read(mediaDeviceProvider);
    MediaIssue? issue;
    final added = <DraftMedia>[];
    for (final file in files) {
      if (state.media.length + added.length >= MediaRules.maxItems) {
        issue = const MediaIssue(MediaIssueCode.tooMany);
        break;
      }
      final isVideo = (file.mimeType?.startsWith('video/') ?? false) || isVideoFilename(file.name);
      final size = await file.length();
      if (!ref.mounted) return;
      if (checkFileSize(isVideo: isVideo, bytes: size) != null) {
        issue = MediaIssue(isVideo ? MediaIssueCode.videoTooLarge : MediaIssueCode.imageTooLarge, fileName: file.name);
        continue;
      }
      if (isVideo) {
        state = state.copyWith(checkingVideo: true);
        final duration = await device.videoDuration(file);
        if (!ref.mounted) return;
        state = state.copyWith(checkingVideo: false);
        if (duration == null) {
          issue = MediaIssue(MediaIssueCode.unreadable, fileName: file.name);
        } else if (checkVideoDuration(duration) != null) {
          issue = MediaIssue(MediaIssueCode.videoTooLong, fileName: file.name, duration: duration);
        } else {
          added.add(DraftMedia(id: _uuid.v4(), file: file, isVideo: true, duration: duration));
        }
      } else {
        final bytes = await file.readAsBytes();
        final dims = await device.imageSize(bytes);
        if (!ref.mounted) return;
        added.add(
          DraftMedia(id: _uuid.v4(), file: file, isVideo: false, bytes: bytes, width: dims?.$1, height: dims?.$2),
        );
      }
    }
    final media = [...state.media, ...added];
    state = state.copyWith(
      media: media,
      activeIndex: media.isEmpty ? 0 : media.length - 1,
      mediaIssue: issue,
      clearMediaIssue: issue == null,
    );
  }

  void selectMedia(int index) => state = state.copyWith(activeIndex: index);

  void removeMedia(int index) {
    final media = [...state.media]..removeAt(index);
    final active = state.activeIndex >= media.length ? media.length - 1 : state.activeIndex;
    state = state.copyWith(media: media, activeIndex: active < 0 ? 0 : active, clearMediaIssue: true);
  }

  /// Glisser-déposer dans la bande de vignettes (`onReorderItem` donne
  /// directement la position finale).
  void reorder(int oldIndex, int newIndex) {
    final media = [...state.media];
    final item = media.removeAt(oldIndex);
    media.insert(newIndex, item);
    state = state.copyWith(media: media, activeIndex: newIndex);
  }

  /// Flèches ← → : déplace le média sélectionné d'un cran.
  void moveActive(int direction) {
    final from = state.activeIndex;
    final to = from + direction;
    if (to < 0 || to >= state.media.length) return;
    final media = [...state.media];
    final item = media.removeAt(from);
    media.insert(to, item);
    state = state.copyWith(media: media, activeIndex: to);
  }

  /// Première image capturée d'une vidéo (aperçu sur mobile).
  void setPoster(String mediaId, Uint8List bytes) => _updateMedia(mediaId, (m) => m.copyWith(posterBytes: bytes));

  // ------------------------------------------------------------ annotation

  void setBrushColor(int index) => state = state.copyWith(
    brush: Brush(colorIndex: index, size: state.brush.size),
  );

  void setBrushSize(double size) => state = state.copyWith(
    brush: Brush(colorIndex: state.brush.colorIndex, size: size),
  );

  /// Début d'un trait : [color] est la couleur du thème résolue par l'écran.
  void startStroke(Offset point, int color) {
    final media = state.activeMedia;
    if (media == null || media.isVideo) return;
    final stroke = Stroke(points: [point], color: color, width: state.brush.size / 360);
    _updateMedia(media.id, (m) => m.copyWith(strokes: [...m.strokes, stroke]));
  }

  void extendStroke(Offset point) {
    final media = state.activeMedia;
    if (media == null || media.strokes.isEmpty) return;
    final strokes = [...media.strokes];
    strokes[strokes.length - 1] = strokes.last.addPoint(point);
    _updateMedia(media.id, (m) => m.copyWith(strokes: strokes));
  }

  void undoStroke() {
    final media = state.activeMedia;
    if (media == null || media.strokes.isEmpty) return;
    final strokes = [...media.strokes]..removeLast();
    _updateMedia(media.id, (m) => m.copyWith(strokes: strokes, clearAnnotation: strokes.isEmpty));
  }

  void clearStrokes() {
    final media = state.activeMedia;
    if (media == null) return;
    _updateMedia(media.id, (m) => m.copyWith(strokes: const [], clearAnnotation: true));
  }

  /// Image annotée exportée (photo + dessin en PNG) qui remplacera la photo.
  void setAnnotated(String mediaId, Uint8List? png) =>
      _updateMedia(mediaId, (m) => png == null ? m.copyWith(clearAnnotation: true) : m.copyWith(annotatedBytes: png));

  void _updateMedia(String id, DraftMedia Function(DraftMedia) update) {
    state = state.copyWith(media: [for (final m in state.media) m.id == id ? update(m) : m]);
  }

  // ------------------------------------------------------------ spot

  void setSpotQuery(String query) => state = state.copyWith(spotQuery: query);

  void pickSpot(String spotId) =>
      state = state.copyWith(spotMode: SpotMode.existing, selectedSpotId: spotId, triedNext: false);

  void changeSpot() => state = state.copyWith(spotMode: SpotMode.pick);

  void startNewSpot() => state = state.copyWith(spotMode: SpotMode.newSpot);

  void cancelNewSpot() => state = state.copyWith(spotMode: SpotMode.pick, triedNext: false);

  /// « Utiliser ce spot » dans l'avertissement de doublon.
  void useDuplicate(String spotId) => pickSpot(spotId);

  void _form(NewSpotForm Function(NewSpotForm) update) => state = state.copyWith(newSpot: update(state.newSpot));

  void setTitle(String v) => _form((f) => f.copyWith(title: v, titleTouched: true));
  void setCategory(Category c) => _form((f) => f.copyWith(category: c));
  void setDescription(String v) => _form((f) => f.copyWith(description: v));
  void ignoreDuplicate() => _form((f) => f.copyWith(dupIgnored: true));

  /// Ajoute un tag normalisé ; refuse un doublon ou un 11e tag.
  void addTag(String raw) {
    final tag = normalizeTagInput(raw);
    if (tag.isEmpty) return;
    final tags = state.newSpot.tags;
    if (tags.contains(tag)) return _form((f) => f.copyWith(tagIssue: TagIssue.duplicate));
    if (tags.length >= maxTags) return _form((f) => f.copyWith(tagIssue: TagIssue.tooMany));
    _form((f) => f.copyWith(tags: [...tags, tag], clearTagIssue: true));
  }

  void removeTag(String tag) => _form((f) => f.copyWith(tags: [...f.tags]..remove(tag), clearTagIssue: true));

  /// Recherche d'adresse : le texte s'affiche tout de suite, la requête
  /// `/geocode/search` part après 350 ms sans frappe (debounce).
  void setAddressQuery(String query) {
    _form((f) => f.copyWith(addressQuery: query));
    _addressDebounce?.cancel();
    _addressDebounce = Timer(const Duration(milliseconds: 350), () {
      if (ref.mounted) _form((f) => f.copyWith(addressSearch: query.trim()));
    });
  }

  void pickAddress(Place place) =>
      _setLocation(PickedLocation(position: place.position, label: place.label, fromGps: false));

  /// Position GPS actuelle + adresse lisible (`/geocode/reverse`).
  Future<void> useGps({String lang = 'fr'}) async {
    _form((f) => f.copyWith(gpsLoading: true));
    ref.invalidate(currentLocationProvider);
    final location = await ref.read(currentLocationProvider.future);
    if (!ref.mounted) return;
    final p = location.position;
    var label = ''; // sans adresse lisible, l'écran affiche « Ma position (GPS) »
    try {
      final place = await ref.read(geocodeRepositoryProvider).reverse(p, lang: lang);
      if (place != null && place.label.isNotEmpty) label = place.label;
    } catch (_) {
      // Géocodage indisponible (hors ligne) : on garde les coordonnées.
    }
    if (!ref.mounted) return;
    _form((f) => f.copyWith(gpsLoading: false));
    _setLocation(PickedLocation(position: p, label: label, fromGps: true, approximate: location.isFallback));
  }

  /// Ajustement de l'épingle sur la mini-carte.
  void moveLocation(GeoPosition position) {
    final current = state.newSpot.location;
    if (current != null) _setLocation(current.moveTo(position));
  }

  void clearLocation() =>
      _form((f) => f.copyWith(clearLocation: true, addressQuery: '', addressSearch: '', dupIgnored: false));

  void _setLocation(PickedLocation location) => _form((f) => f.copyWith(location: location, dupIgnored: false));

  // ------------------------------------------------------------ légende

  void setCaption(String caption) => state = state.copyWith(caption: caption);

  // ------------------------------------------------------------ publication

  /// Publie : UUID générés ici, médias copiés en local, puis mise en file
  /// `create_post` (envoi immédiat si en ligne, OFF-07).
  Future<PublishOutcome?> publish() async {
    if (state.publish is PublishInProgress || !canLeave(4)) return null;
    state = state.copyWith(publish: const PublishInProgress());
    try {
      final payload = await _buildPayload();
      final sync = ref.read(createPostSyncProvider);
      await sync.enqueue(payload.postId, createPostOpType, payload.toJson());
      if (!ref.read(isOnlineProvider)) {
        state = state.copyWith(publish: const PublishIdle());
        return PublishedOffline(payload.postId);
      }
      final op = await _waitForSync(payload.postId);
      if (op == null) {
        state = state.copyWith(publish: const PublishIdle());
        return PublishedOnline(postId: payload.postId, spotId: payload.spotId, spotTitle: payload.spotTitle);
      }
      if (op.isFailed) {
        // Refus définitif (422, 403…) : on retire l'opération et on laisse
        // l'utilisateur corriger puis republier.
        await sync.discard(op.id);
        final error = op.lastError ?? 'error';
        state = state.copyWith(publish: PublishError(error));
        return PublishRejected(error);
      }
      state = state.copyWith(publish: const PublishIdle());
      return PublishedOffline(payload.postId);
    } catch (error) {
      state = state.copyWith(publish: PublishError(error));
      return PublishRejected(error);
    }
  }

  Future<CreatePostPayload> _buildPayload() async {
    final store = ref.read(localMediaStoreProvider);
    final postId = _uuid.v4();
    final items = <PendingMediaItem>[];
    for (var i = 0; i < state.media.length; i++) {
      final m = state.media[i];
      final key = '${postId}_$i';
      if (m.isVideo) {
        final poster = m.posterBytes;
        items.add(
          PendingMediaItem(
            ref: await store.saveFile(key, m.file),
            filename: m.file.name.isEmpty ? 'video.mp4' : m.file.name,
            isVideo: true,
            durationSec: (m.duration?.inMilliseconds ?? 0) / 1000,
            posterRef: poster == null ? null : await store.saveBytes('${key}_poster', poster, 'poster.png'),
          ),
        );
      } else {
        final annotated = m.annotatedBytes;
        final name = annotated != null ? 'photo_$i.png' : (m.file.name.isEmpty ? 'photo_$i.jpg' : m.file.name);
        items.add(
          PendingMediaItem(
            ref: await store.saveBytes(key, annotated ?? m.bytes!, name),
            filename: name,
            isVideo: false,
          ),
        );
      }
    }
    final isNew = state.spotMode == SpotMode.newSpot;
    final form = state.newSpot;
    final spotId = isNew ? _uuid.v4() : state.selectedSpotId!;
    final existingTitle = ref.read(spotsByIdProvider)[spotId]?.title ?? '';
    return CreatePostPayload(
      postId: postId,
      spotId: spotId,
      spotTitle: isNew ? form.title.trim() : existingTitle,
      media: items,
      caption: state.caption.trim(),
      newSpot: isNew
          ? SpotDraft(
              id: spotId,
              title: form.title.trim(),
              description: form.description.trim(),
              category: form.category!,
              address: form.location!.label,
              location: form.location!.position,
              tags: form.tags,
            )
          : null,
    );
  }

  /// Attend la fin de l'envoi : `null` = envoyé (retiré de la file), sinon
  /// l'opération en échec ou retentée plus tard (réseau coupé).
  Future<PendingOp?> _waitForSync(String id) async {
    final queue = ref.read(offlineQueueProvider);
    try {
      final ops = await queue
          .watch()
          .firstWhere((ops) {
            final op = ops.firstWhereOrNull((o) => o.id == id);
            return op == null || op.isFailed || op.attempts > 0;
          })
          .timeout(const Duration(seconds: 90));
      return ops.firstWhereOrNull((o) => o.id == id);
    } on TimeoutException {
      return (await queue.all()).firstWhereOrNull((o) => o.id == id);
    }
  }
}

final createPostProvider = NotifierProvider.autoDispose<CreatePostNotifier, CreateState>(CreatePostNotifier.new);
