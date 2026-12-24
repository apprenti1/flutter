/// Règles des médias d'un post (`MEDIA_RULES` de data.js, MEDIA-02 à MEDIA-07).
class MediaRules {
  const MediaRules._();

  static const int maxItems = 10;
  static const int maxVideoSeconds = 60;
  static const int maxImageBytes = 5 * 1024 * 1024; // 5 242 880
  static const int maxVideoBytes = 50 * 1024 * 1024; // 52 428 800
}

enum MediaError { tooManyItems, videoTooLong, fileTooLarge, empty }

/// Peut-on ajouter un média de plus à une sélection de [currentCount] ? (MEDIA-07)
MediaError? checkCanAddMedia(int currentCount) =>
    currentCount >= MediaRules.maxItems ? MediaError.tooManyItems : null;

/// Vidéo acceptée si sa durée est ≤ 60 s, borne incluse (MEDIA-04).
MediaError? checkVideoDuration(Duration duration) =>
    duration.inMilliseconds > MediaRules.maxVideoSeconds * 1000
        ? MediaError.videoTooLong
        : null;

/// Taille maximale selon le type (MEDIA-02).
MediaError? checkFileSize({required bool isVideo, required int bytes}) {
  final max = isVideo ? MediaRules.maxVideoBytes : MediaRules.maxImageBytes;
  return bytes > max ? MediaError.fileTooLarge : null;
}

/// Un post doit avoir de 1 à 10 médias (POST-03).
MediaError? checkMediaCount(int count) {
  if (count == 0) return MediaError.empty;
  if (count > MediaRules.maxItems) return MediaError.tooManyItems;
  return null;
}

/// Type déduit du nom de fichier (MEDIA-01, décision 11 : MP4 pour la vidéo).
bool isVideoFilename(String name) {
  final lower = name.toLowerCase();
  return lower.endsWith('.mp4') || lower.endsWith('.mov') || lower.endsWith('.webm');
}
