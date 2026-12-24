import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/suggestion_repository.dart';
import '../datasources/collections.dart';

/// TODO(zone B pour `submit`, zone G pour `watchAll`) : implémenter
/// (`POST /spots/{id}/suggestions`, lecture `editSuggestions` avec `ModerationDto.suggestion`).
class SuggestionRepositoryImpl implements SuggestionRepository {
  SuggestionRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  @override
  Future<String> submit(String spotId, Map<String, dynamic> changes, String reason) =>
      throw UnimplementedError('Zone B : SuggestionRepository.submit');

  @override
  Stream<List<EditSuggestion>> watchAll({SuggestionStatus? status}) =>
      throw UnimplementedError('Zone G : SuggestionRepository.watchAll');
}
