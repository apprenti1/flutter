import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/suggestion_repository.dart';
import '../datasources/collections.dart';
import '../dtos/moderation_dto.dart';

/// Propositions de modification d'un spot.
/// `submit` : zone B (page Spot) ; `watchAll` : zone G (back-office).
class SuggestionRepositoryImpl implements SuggestionRepository {
  SuggestionRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  /// `POST /spots/{id}/suggestions` → 201 `{id}`.
  /// 400 (l'utilisateur peut modifier lui-même) et 409 (une proposition est
  /// déjà en attente, ou spot fusionné) remontent en `Failure` typées.
  @override
  Future<String> submit(String spotId, Map<String, dynamic> changes, String reason) async {
    final json = await api.post(
      '/spots/$spotId/suggestions',
      body: {'changes': changes, 'reason': reason.trim()},
    );
    return (json is Map ? json['id'] as String? : null) ?? '';
  }

  @override
  Stream<List<EditSuggestion>> watchAll({SuggestionStatus? status}) => col.editSuggestions
      .orderBy('createdAt', descending: true)
      .snapshots()
      // Filtre du statut dans l'app : évite un index composite statut + date.
      .map((snap) => snap.docs
          .map(ModerationDto.suggestion)
          .where((s) => status == null || s.status == status)
          .toList());
}
