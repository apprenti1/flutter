import '../../../domain/entities/entities.dart';

/// Un média du post en attente : la référence du fichier local et, une fois
/// envoyé, le [Media] renvoyé par `POST /media` (pour ne pas le renvoyer en
/// cas de reprise, OFF-15).
class PendingMediaItem {
  const PendingMediaItem({
    required this.ref,
    required this.filename,
    required this.isVideo,
    this.durationSec,
    this.posterRef,
    this.uploaded,
  });

  /// Référence dans le `LocalMediaStore` (chemin de fichier ou clé mémoire).
  final String ref;
  final String filename;
  final bool isVideo;
  final double? durationSec;

  /// Première image capturée de la vidéo, si elle existe.
  final String? posterRef;
  final Media? uploaded;

  PendingMediaItem withUploaded(Media media) => PendingMediaItem(
    ref: ref,
    filename: filename,
    isVideo: isVideo,
    durationSec: durationSec,
    posterRef: posterRef,
    uploaded: media,
  );

  Map<String, dynamic> toJson() => {
    'ref': ref,
    'filename': filename,
    'isVideo': isVideo,
    if (durationSec != null) 'durationSec': durationSec,
    if (posterRef != null) 'posterRef': posterRef,
    if (uploaded != null) 'uploaded': uploaded!.toJson(),
  };

  factory PendingMediaItem.fromJson(Map<String, dynamic> json) => PendingMediaItem(
    ref: json['ref'] as String,
    filename: json['filename'] as String,
    isVideo: json['isVideo'] as bool? ?? false,
    durationSec: (json['durationSec'] as num?)?.toDouble(),
    posterRef: json['posterRef'] as String?,
    uploaded: json['uploaded'] == null ? null : Media.fromJson(Map<String, dynamic>.from(json['uploaded'] as Map)),
  );
}

/// Contenu de l'opération `create_post` de la file d'envoi.
///
/// Les UUID du post et du spot sont générés par l'app : renvoyer la même
/// opération après une coupure ne crée pas de doublon (OFF-04, 200 = déjà créé).
class CreatePostPayload {
  const CreatePostPayload({
    required this.postId,
    required this.spotId,
    required this.spotTitle,
    required this.media,
    this.caption = '',
    this.newSpot,
    this.spotCreated = false,
  });

  final String postId;
  final String spotId;

  /// Nom du spot (toast, post « en attente » dans le fil).
  final String spotTitle;
  final List<PendingMediaItem> media;
  final String caption;

  /// Spot à créer avant le post (null si le post va sur un spot existant).
  final SpotDraft? newSpot;

  /// Le nouveau spot a déjà été créé (reprise après une erreur sur le post).
  final bool spotCreated;

  CreatePostPayload copyWith({List<PendingMediaItem>? media, bool? spotCreated}) => CreatePostPayload(
    postId: postId,
    spotId: spotId,
    spotTitle: spotTitle,
    media: media ?? this.media,
    caption: caption,
    newSpot: newSpot,
    spotCreated: spotCreated ?? this.spotCreated,
  );

  Map<String, dynamic> toJson() => {
    'postId': postId,
    'spotId': spotId,
    'spotTitle': spotTitle,
    'media': [for (final m in media) m.toJson()],
    'caption': caption,
    if (newSpot != null) 'newSpot': newSpot!.toJson(),
    'spotCreated': spotCreated,
  };

  factory CreatePostPayload.fromJson(Map<String, dynamic> json) => CreatePostPayload(
    postId: json['postId'] as String,
    spotId: json['spotId'] as String,
    spotTitle: json['spotTitle'] as String? ?? '',
    media: [for (final m in json['media'] as List) PendingMediaItem.fromJson(Map<String, dynamic>.from(m as Map))],
    caption: json['caption'] as String? ?? '',
    newSpot: json['newSpot'] == null ? null : SpotDraft.fromJson(Map<String, dynamic>.from(json['newSpot'] as Map)),
    spotCreated: json['spotCreated'] as bool? ?? false,
  );
}
