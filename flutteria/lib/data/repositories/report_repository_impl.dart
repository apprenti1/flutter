import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/collections.dart';
import '../dtos/moderation_dto.dart';
import '../dtos/read_helpers.dart';

/// Signalements : envoi par l'API (zone A) ; la liste des modérateurs
/// (`watchAll`) est implémentée par la zone G.
class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  /// `POST /reports` : 201 (nouveau) ou 200 (déjà signalé, MOD-09).
  @override
  Future<ReportResult> report(ReportDraft draft) async {
    final d = readMap(await api.post('/reports', body: draft.toJson()));
    return ReportResult(id: readString(d['id']), autoHidden: d['autoHidden'] == true);
  }

  @override
  Stream<List<Report>> watchAll({ReportStatus? status}) => col.reports
      .orderBy('createdAt', descending: true)
      .snapshots()
      // Filtre du statut dans l'app : évite un index composite statut + date.
      .map((snap) => snap.docs
          .map(ModerationDto.report)
          .where((r) => status == null || r.status == status)
          .toList());
}
