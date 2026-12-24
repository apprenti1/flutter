import '../entities/entities.dart';

/// Envoi des fichiers sur le serveur (remplace Cloud Storage).
abstract interface class MediaRepository {
  /// `POST /media` : image ou vidéo MP4. [durationSec] est la durée mesurée
  /// par l'app (le serveur la recontrôle si ffprobe est disponible).
  Future<Media> upload({
    required List<int> bytes,
    required String filename,
    double? durationSec,
  });

  /// `POST /photos` : image seule (avatars). Retourne l'URL.
  Future<String> uploadPhoto({required List<int> bytes, required String filename});
}
