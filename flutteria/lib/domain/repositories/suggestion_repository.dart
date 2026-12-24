import '../entities/entities.dart';

/// Propositions de modification (zone B pour l'envoi, zone G pour la liste).
abstract interface class SuggestionRepository {
  /// `POST /spots/{id}/suggestions` avec `{changes: {champ: valeur}, reason}`.
  Future<String> submit(String spotId, Map<String, dynamic> changes, String reason);

  /// Toutes les propositions, ou celles d'un statut, `createdAt` décroissant.
  Stream<List<EditSuggestion>> watchAll({SuggestionStatus? status});

  /// Mes propositions (Paramètres > Mes propositions), `createdAt` décroissant.
  Stream<List<EditSuggestion>> watchMine(String uid);

  /// `true` si j'ai une proposition en attente sur ce spot (bandeau de la page Spot).
  Stream<bool> watchMyPendingFor(String spotId, String uid);
}
