import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

/// Accès à la caméra, à la galerie et aux infos des fichiers.
/// Interface séparée pour pouvoir la remplacer par un faux dans les tests.
abstract interface class MediaDevice {
  Future<XFile?> takePhoto();
  Future<XFile?> recordVideo();
  Future<List<XFile>> pickFromGallery();

  /// Durée d'une vidéo, ou `null` si elle est illisible.
  Future<Duration?> videoDuration(XFile file);

  /// Largeur et hauteur d'une image, ou `null` si on ne peut pas la décoder.
  Future<(int, int)?> imageSize(Uint8List bytes);
}

class ImagePickerMediaDevice implements MediaDevice {
  final _picker = ImagePicker();

  // Photos réduites à 2048 px et recompressées : elles restent sous 5 Mo (MEDIA-02).
  @override
  Future<XFile?> takePhoto() =>
      _picker.pickImage(source: ImageSource.camera, maxWidth: 2048, maxHeight: 2048, imageQuality: 85);

  @override
  Future<XFile?> recordVideo() =>
      _picker.pickVideo(source: ImageSource.camera, maxDuration: const Duration(seconds: 60));

  @override
  Future<List<XFile>> pickFromGallery() => _picker.pickMultipleMedia(maxWidth: 2048, maxHeight: 2048, imageQuality: 85);

  @override
  Future<Duration?> videoDuration(XFile file) async {
    // Web : le fichier est une URL blob: ; mobile : un chemin local.
    final controller = kIsWeb
        ? VideoPlayerController.networkUrl(Uri.parse(file.path))
        : VideoPlayerController.file(File(file.path));
    try {
      await controller.initialize().timeout(const Duration(seconds: 10));
      final d = controller.value.duration;
      return d == Duration.zero ? null : d;
    } catch (_) {
      return null;
    } finally {
      await controller.dispose();
    }
  }

  @override
  Future<(int, int)?> imageSize(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final size = (frame.image.width, frame.image.height);
      frame.image.dispose();
      codec.dispose();
      return size;
    } catch (_) {
      return null;
    }
  }
}

final mediaDeviceProvider = Provider<MediaDevice>((ref) => ImagePickerMediaDevice());
