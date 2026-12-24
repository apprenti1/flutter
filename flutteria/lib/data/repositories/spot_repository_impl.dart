import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/spot_repository.dart';
import '../datasources/collections.dart';
import '../dtos/spot_dto.dart';

class SpotRepositoryImpl implements SpotRepository {
  SpotRepositoryImpl(this._col, this._api);

  final Collections _col;
  final ApiClient _api;

  @override
  Stream<List<Spot>> watchAll() => _col.spots.snapshots().map(
    (snap) => snap.docs.map(SpotDto.fromFirestore).toList(),
  );

  @override
  Stream<Spot?> watch(String spotId) => _col.spots.doc(spotId).snapshots().map(
    (doc) => doc.exists ? SpotDto.fromFirestore(doc) : null,
  );

  @override
  Future<String> create(SpotDraft draft) async {
    final json = await _api.post('/spots', body: draft.toJson());
    return (json as Map)['id'] as String? ?? draft.id;
  }

  @override
  Future<void> update(String spotId, Map<String, dynamic> changes) =>
      _api.patch('/spots/$spotId', body: changes);

  @override
  Future<void> delete(String spotId) => _api.delete('/spots/$spotId');
}
