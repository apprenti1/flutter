import '../entities/entities.dart';

/// Spots : lecture Firestore en temps réel, écriture par l'API.
abstract interface class SpotRepository {
  /// Tous les spots actifs (décision 22 : filtrage géographique dans l'app).
  Stream<List<Spot>> watchAll();

  /// Un spot, ou `null` s'il n'existe pas.
  Stream<Spot?> watch(String spotId);

  /// `POST /spots` (idempotent : 201 ou 200). Retourne l'id.
  Future<String> create(SpotDraft draft);

  /// `PATCH /spots/{id}` avec un sous-ensemble des champs éditables (SPOT-21).
  /// Clés : title, description, category, address, location, tags.
  Future<void> update(String spotId, Map<String, dynamic> changes);

  /// `DELETE /spots/{id}` (SPOT-22).
  Future<void> delete(String spotId);
}
