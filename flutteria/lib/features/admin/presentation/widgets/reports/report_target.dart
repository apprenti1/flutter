// Cible d'un groupe de signalements : le post, commentaire, spot ou compte
// visé, retrouvé dans les flux temps réel (null s'il a été supprimé).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../data/providers.dart';
import '../../../../../domain/entities/entities.dart';
import '../../providers/admin_providers.dart';

class ReportTarget {
  const ReportTarget({required this.type, required this.id, this.post, this.comment, this.spot, this.user, this.loading = false});

  final ReportTargetType type;
  final String id;
  final Post? post;
  final Comment? comment;
  final Spot? spot;
  final AppUser? user;

  /// Commentaires encore en chargement : on ne conclut pas à une suppression.
  final bool loading;

  bool get exists =>
      loading ||
      switch (type) {
        ReportTargetType.post => post != null,
        ReportTargetType.comment => comment != null,
        ReportTargetType.spot => spot != null && !spot!.isMerged,
        ReportTargetType.user => user != null,
      };

  /// Titre court (maquette `targetTitle`) : légende, texte, nom du spot, nom.
  String title(AppLocalizations l10n) => switch (type) {
    ReportTargetType.post => post?.caption ?? id,
    ReportTargetType.comment => comment?.text ?? (loading ? '…' : id),
    ReportTargetType.spot => spot?.title ?? id,
    ReportTargetType.user => user == null ? id : '${user!.displayName} (@${user!.handle})',
  };
}

/// Clé : type, id de la cible, post parent (commentaire).
typedef ReportTargetKey = (ReportTargetType, String, String?);

final reportTargetProvider = Provider.autoDispose.family<ReportTarget, ReportTargetKey>((ref, key) {
  final (type, id, postId) = key;
  switch (type) {
    case ReportTargetType.post:
      return ReportTarget(type: type, id: id, post: ref.watch(adminPostsByIdProvider)[id]);
    case ReportTargetType.spot:
      return ReportTarget(type: type, id: id, spot: ref.watch(spotsByIdProvider)[id]);
    case ReportTargetType.user:
      return ReportTarget(type: type, id: id, user: ref.watch(adminUsersByIdProvider)[id]);
    case ReportTargetType.comment:
      if (postId == null) return ReportTarget(type: type, id: id);
      final comments = ref.watch(adminCommentsProvider(postId));
      return ReportTarget(
        type: type,
        id: id,
        comment: comments.value?.where((c) => c.id == id).firstOrNull,
        loading: comments.isLoading && !comments.hasValue,
      );
  }
});
