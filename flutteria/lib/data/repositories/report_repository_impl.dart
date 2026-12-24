import '../../core/api/api_client.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/collections.dart';
import '../dtos/moderation_dto.dart';

/// TODO(zone A pour `report`, zone G pour `watchAll`) : implémenter
/// (`POST /reports`, lecture `reports` avec `ModerationDto.report`).
class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this.col, this.api);

  final Collections col;
  final ApiClient api;

  @override
  Future<ReportResult> report(ReportDraft draft) =>
      throw UnimplementedError('Zone A : ReportRepository.report');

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
