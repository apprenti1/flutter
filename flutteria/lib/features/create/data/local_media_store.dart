import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Garde les médias d'un post en attente d'envoi, pour que la file d'envoi
/// survive à une coupure réseau (OFF-15).
///
/// - Mobile : fichiers copiés dans le dossier documents de l'app (ils
///   survivent au redémarrage, comme la file drift).
/// - Web : octets gardés en mémoire (perdus au rechargement de la page,
///   comme la file d'envoi web).
abstract interface class LocalMediaStore {
  /// Enregistre des octets et retourne une référence à mettre dans le payload.
  Future<String> saveBytes(String key, Uint8List bytes, String filename);

  /// Enregistre un fichier choisi (vidéo) sans tout charger en mémoire sur mobile.
  Future<String> saveFile(String key, XFile file);

  Future<Uint8List> read(String ref);

  Future<void> delete(String ref);
}

/// Version en mémoire (web et tests).
class MemoryMediaStore implements LocalMediaStore {
  final _data = <String, Uint8List>{};

  @override
  Future<String> saveBytes(String key, Uint8List bytes, String filename) async {
    final ref = 'mem:$key';
    _data[ref] = bytes;
    return ref;
  }

  @override
  Future<String> saveFile(String key, XFile file) async => saveBytes(key, await file.readAsBytes(), file.name);

  @override
  Future<Uint8List> read(String ref) async {
    final bytes = _data[ref];
    // Page rechargée : le média n'existe plus, l'opération passe en échec.
    if (bytes == null) throw StateError('Média local introuvable : $ref');
    return bytes;
  }

  @override
  Future<void> delete(String ref) async => _data.remove(ref);
}

/// Version fichiers (Android, iOS, desktop).
class FileMediaStore implements LocalMediaStore {
  Future<Directory> _dir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/pending_media');
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  String _ext(String filename) {
    final dot = filename.lastIndexOf('.');
    return dot < 0 ? '' : filename.substring(dot).toLowerCase();
  }

  @override
  Future<String> saveBytes(String key, Uint8List bytes, String filename) async {
    final file = File('${(await _dir()).path}/$key${_ext(filename)}');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  @override
  Future<String> saveFile(String key, XFile file) async {
    final path = '${(await _dir()).path}/$key${_ext(file.name)}';
    await file.saveTo(path);
    return path;
  }

  @override
  Future<Uint8List> read(String ref) => File(ref).readAsBytes();

  @override
  Future<void> delete(String ref) async {
    final file = File(ref);
    if (file.existsSync()) await file.delete();
  }
}

final localMediaStoreProvider = Provider<LocalMediaStore>((ref) => kIsWeb ? MemoryMediaStore() : FileMediaStore());
