import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/media_repository.dart';

class MediaRepositoryImpl implements MediaRepository {
  MediaRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Media> upload({
    required List<int> bytes,
    required String filename,
    double? durationSec,
  }) async {
    final json = await _api.uploadFile(
      '/media',
      bytes: bytes,
      filename: filename,
      fields: {if (durationSec != null) 'durationSec': durationSec.toStringAsFixed(2)},
    );
    return Media.fromJson(Map<String, dynamic>.from(json as Map));
  }

  @override
  Future<String> uploadPhoto({required List<int> bytes, required String filename}) async {
    final json = await _api.uploadFile('/photos', bytes: bytes, filename: filename);
    return (json as Map)['url'] as String;
  }
}
