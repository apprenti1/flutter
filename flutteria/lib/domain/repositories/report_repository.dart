import '../entities/entities.dart';

/// Signalements (zone A pour l'envoi, zone G pour la liste).
abstract interface class ReportRepository {
  /// `POST /reports`.
  Future<ReportResult> report(ReportDraft draft);

  /// Signalements, `createdAt` décroissant (lecture réservée aux modérateurs).
  Stream<List<Report>> watchAll({ReportStatus? status});
}
