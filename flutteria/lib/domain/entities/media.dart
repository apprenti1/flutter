import 'value_equality.dart';

enum MediaType {
  image,
  video;

  static MediaType fromWire(String? value) =>
      value == 'video' ? MediaType.video : MediaType.image;
}

/// Un média d'un post (photo ou vidéo ≤ 60 s), §2.6 Media.
class Media with ValueEquality {
  const Media({
    required this.type,
    required this.url,
    this.posterUrl,
    this.durationSec,
    this.width,
    this.height,
  });

  final MediaType type;
  final String url;

  /// Image affichée avant la lecture d'une vidéo (obligatoire pour une vidéo).
  final String? posterUrl;
  final double? durationSec;
  final int? width;
  final int? height;

  bool get isVideo => type == MediaType.video;

  /// Vignette : le poster pour une vidéo, l'image sinon.
  String get thumbnailUrl => isVideo ? (posterUrl ?? url) : url;

  /// Rapport largeur / hauteur s'il est connu (sinon 4:5 comme Instagram).
  double get aspectRatio =>
      (width != null && height != null && height! > 0) ? width! / height! : 4 / 5;

  Media copyWith({String? url, String? posterUrl, double? durationSec}) => Media(
    type: type,
    url: url ?? this.url,
    posterUrl: posterUrl ?? this.posterUrl,
    durationSec: durationSec ?? this.durationSec,
    width: width,
    height: height,
  );

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'url': url,
    if (posterUrl != null) 'posterUrl': posterUrl,
    if (durationSec != null) 'durationSec': durationSec,
    if (width != null) 'width': width,
    if (height != null) 'height': height,
  };

  factory Media.fromJson(Map<String, dynamic> json) => Media(
    type: MediaType.fromWire(json['type'] as String?),
    url: json['url'] as String? ?? '',
    posterUrl: (json['posterUrl'] ?? json['poster']) as String?,
    durationSec: ((json['durationSec'] ?? json['duration']) as num?)?.toDouble(),
    width: (json['width'] as num?)?.toInt(),
    height: (json['height'] as num?)?.toInt(),
  );

  @override
  List<Object?> get props => [type, url, posterUrl, durationSec, width, height];
}
