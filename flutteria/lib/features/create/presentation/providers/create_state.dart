import 'dart:typed_data';
import 'dart:ui' show Offset;

import 'package:image_picker/image_picker.dart';

import '../../../../domain/entities/entities.dart';

/// État de l'assistant de création (4 étapes). Classes immuables : le
/// Notifier remplace l'état à chaque changement (pas de `setState` global).

/// Un trait de dessin sur une photo (étape 2).
///
/// Les points sont en coordonnées relatives (0 à 1) pour que le dessin reste
/// au même endroit quelle que soit la taille d'affichage ; [width] est relatif
/// à la largeur de la photo (comme la maquette : taille / 360).
class Stroke {
  const Stroke({required this.points, required this.color, required this.width});

  final List<Offset> points;

  /// Couleur ARGB 32 bits (le domaine du dessin ne dépend pas du thème).
  final int color;
  final double width;

  Stroke addPoint(Offset p) => Stroke(points: [...points, p], color: color, width: width);
}

/// Un média choisi mais pas encore envoyé (photo ou vidéo locale).
class DraftMedia {
  const DraftMedia({
    required this.id,
    required this.file,
    required this.isVideo,
    this.bytes,
    this.annotatedBytes,
    this.strokes = const [],
    this.width,
    this.height,
    this.duration,
    this.posterBytes,
  });

  final String id;

  /// Fichier d'origine (chemin sur mobile, URL `blob:` sur le web).
  final XFile file;
  final bool isVideo;

  /// Octets de la photo d'origine (null pour une vidéo).
  final Uint8List? bytes;

  /// Photo + dessin fusionnés en PNG (étape 2), remplace la photo à l'envoi.
  final Uint8List? annotatedBytes;
  final List<Stroke> strokes;
  final int? width;
  final int? height;

  /// Durée d'une vidéo (lue avec `video_player`).
  final Duration? duration;

  /// Première image de la vidéo (si on a pu la capturer), envoyée comme poster.
  final Uint8List? posterBytes;

  /// Image à afficher : la version annotée si elle existe.
  Uint8List? get displayBytes => annotatedBytes ?? bytes;

  /// Rapport largeur / hauteur (4:5 si inconnu).
  double get aspectRatio => (width != null && height != null && height! > 0) ? width! / height! : 4 / 5;

  DraftMedia copyWith({
    Uint8List? annotatedBytes,
    bool clearAnnotation = false,
    List<Stroke>? strokes,
    Uint8List? posterBytes,
  }) => DraftMedia(
    id: id,
    file: file,
    isVideo: isVideo,
    bytes: bytes,
    annotatedBytes: clearAnnotation ? null : (annotatedBytes ?? this.annotatedBytes),
    strokes: strokes ?? this.strokes,
    width: width,
    height: height,
    duration: duration,
    posterBytes: posterBytes ?? this.posterBytes,
  );
}

/// Problème rencontré en ajoutant un média (traduit par l'écran).
enum MediaIssueCode { tooMany, videoTooLong, imageTooLarge, videoTooLarge, unreadable, pickFailed }

class MediaIssue {
  const MediaIssue(this.code, {this.fileName = '', this.duration});
  final MediaIssueCode code;
  final String fileName;
  final Duration? duration;
}

/// Comment l'étape 3 choisit le spot : dans la liste, spot déjà choisi, ou nouveau spot.
enum SpotMode { pick, existing, newSpot }

/// Position choisie pour un nouveau spot (GPS ou adresse géocodée).
class PickedLocation {
  const PickedLocation({required this.position, required this.label, required this.fromGps, this.approximate = false});

  final GeoPosition position;
  final String label;
  final bool fromGps;

  /// GPS indisponible : on a pris la position de repli (place de la République).
  final bool approximate;

  PickedLocation moveTo(GeoPosition p) =>
      PickedLocation(position: p, label: label, fromGps: fromGps, approximate: approximate);
}

/// Erreur de saisie d'un tag (affichée sous le champ).
enum TagIssue { duplicate, tooMany }

/// Formulaire « Créer un nouveau spot ».
class NewSpotForm {
  const NewSpotForm({
    this.title = '',
    this.category,
    this.location,
    this.addressQuery = '',
    this.addressSearch = '',
    this.gpsLoading = false,
    this.tags = const [],
    this.tagIssue,
    this.description = '',
    this.dupIgnored = false,
    this.titleTouched = false,
  });

  final String title;
  final Category? category;
  final PickedLocation? location;

  /// Texte tapé dans la recherche d'adresse…
  final String addressQuery;

  /// … et texte réellement recherché (après la pause de 350 ms).
  final String addressSearch;
  final bool gpsLoading;
  final List<String> tags;
  final TagIssue? tagIssue;
  final String description;

  /// « Non, c'est un autre lieu » : l'avertissement de doublon est ignoré.
  final bool dupIgnored;

  /// Le nom a été modifié : on affiche son erreur en temps réel.
  final bool titleTouched;

  NewSpotForm copyWith({
    String? title,
    Category? category,
    PickedLocation? location,
    bool clearLocation = false,
    String? addressQuery,
    String? addressSearch,
    bool? gpsLoading,
    List<String>? tags,
    TagIssue? tagIssue,
    bool clearTagIssue = false,
    String? description,
    bool? dupIgnored,
    bool? titleTouched,
  }) => NewSpotForm(
    title: title ?? this.title,
    category: category ?? this.category,
    location: clearLocation ? null : (location ?? this.location),
    addressQuery: addressQuery ?? this.addressQuery,
    addressSearch: addressSearch ?? this.addressSearch,
    gpsLoading: gpsLoading ?? this.gpsLoading,
    tags: tags ?? this.tags,
    tagIssue: clearTagIssue ? null : (tagIssue ?? this.tagIssue),
    description: description ?? this.description,
    dupIgnored: dupIgnored ?? this.dupIgnored,
    titleTouched: titleTouched ?? this.titleTouched,
  );
}

/// Pinceau de l'étape 2 : index dans la palette et épaisseur (2 à 28 px).
class Brush {
  const Brush({this.colorIndex = 0, this.size = 8});
  final int colorIndex;
  final double size;
}

/// État de la publication (classe scellée : pas d'état implicite).
sealed class PublishStatus {
  const PublishStatus();
}

class PublishIdle extends PublishStatus {
  const PublishIdle();
}

class PublishInProgress extends PublishStatus {
  const PublishInProgress();
}

class PublishError extends PublishStatus {
  const PublishError(this.error);
  final Object error;
}

/// État complet de l'assistant.
class CreateState {
  const CreateState({
    this.step = 1,
    this.media = const [],
    this.activeIndex = 0,
    this.checkingVideo = false,
    this.mediaIssue,
    this.brush = const Brush(),
    this.spotMode = SpotMode.pick,
    this.selectedSpotId,
    this.spotQuery = '',
    this.newSpot = const NewSpotForm(),
    this.triedNext = false,
    this.caption = '',
    this.publish = const PublishIdle(),
  });

  /// Étape courante, de 1 à 4.
  final int step;
  final List<DraftMedia> media;
  final int activeIndex;
  final bool checkingVideo;
  final MediaIssue? mediaIssue;
  final Brush brush;
  final SpotMode spotMode;
  final String? selectedSpotId;
  final String spotQuery;
  final NewSpotForm newSpot;

  /// « Suivant » a été tenté à l'étape 3 : on montre toutes les erreurs.
  final bool triedNext;
  final String caption;
  final PublishStatus publish;

  DraftMedia? get activeMedia => media.isEmpty ? null : media[activeIndex.clamp(0, media.length - 1)];

  /// Quelque chose a été saisi : fermer demande confirmation.
  bool get isDirty => media.isNotEmpty || caption.isNotEmpty || spotMode == SpotMode.newSpot;

  CreateState copyWith({
    int? step,
    List<DraftMedia>? media,
    int? activeIndex,
    bool? checkingVideo,
    MediaIssue? mediaIssue,
    bool clearMediaIssue = false,
    Brush? brush,
    SpotMode? spotMode,
    String? selectedSpotId,
    String? spotQuery,
    NewSpotForm? newSpot,
    bool? triedNext,
    String? caption,
    PublishStatus? publish,
  }) => CreateState(
    step: step ?? this.step,
    media: media ?? this.media,
    activeIndex: activeIndex ?? this.activeIndex,
    checkingVideo: checkingVideo ?? this.checkingVideo,
    mediaIssue: clearMediaIssue ? null : (mediaIssue ?? this.mediaIssue),
    brush: brush ?? this.brush,
    spotMode: spotMode ?? this.spotMode,
    selectedSpotId: selectedSpotId ?? this.selectedSpotId,
    spotQuery: spotQuery ?? this.spotQuery,
    newSpot: newSpot ?? this.newSpot,
    triedNext: triedNext ?? this.triedNext,
    caption: caption ?? this.caption,
    publish: publish ?? this.publish,
  );
}
