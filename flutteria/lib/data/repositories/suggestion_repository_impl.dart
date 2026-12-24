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

  /// Les règles n'autorisent un utilisateur qu'à lire SES propositions : la
  /// requête doit donc filtrer sur `authorId == uid` (SEC-29). Tri dans l'app
  /// (pas d'index composite auteur + date).
  @override
  Stream<List<EditSuggestion>> watchMine(String uid) => col.editSuggestions
      .where('authorId', isEqualTo: uid)
      .snapshots()
      .map((snap) {
        final list = snap.docs.map(ModerationDto.suggestion).toList();
        final epoch = DateTime.fromMillisecondsSinceEpoch(0);
        list.sort((a, b) => (b.createdAt ?? epoch).compareTo(a.createdAt ?? epoch));
        return list;
      });

  /// Même requête que [watchMine], filtrée sur le spot et le statut dans l'app.
  @override
  Stream<bool> watchMyPendingFor(String spotId, String uid) => watchMine(uid)
      .map((list) => list.any((s) => s.spotId == spotId && s.status == SuggestionStatus.pending))
      .distinct();
}
