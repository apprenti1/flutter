// Petites aides d'affichage du back-office : dates, couleurs dérivées du
// thème, nom d'un utilisateur à partir de son uid.
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spot_colors.dart';
import '../../../../../domain/entities/entities.dart';

/// « 12 nov. 2026 » / « 12 Nov 2026 ».
String adminDate(BuildContext context, DateTime? date) =>
    date == null ? '—' : DateFormat.yMMMd(context.languageCode).format(date.toLocal());

/// « 12 nov. 2026 14:05 ».
String adminDateTime(BuildContext context, DateTime? date) =>
    date == null ? '—' : DateFormat.yMMMd(context.languageCode).add_Hm().format(date.toLocal());

/// « 12 nov. » (axe du graphique).
String adminShortDay(BuildContext context, DateTime day) =>
    DateFormat.MMMd(context.languageCode).format(day);

/// « mardi 10 décembre 2026 » (en-têtes de jour du journal).
String adminLongDay(BuildContext context, DateTime date) {
  final text = DateFormat.yMMMMEEEEd(context.languageCode).format(date.toLocal());
  return text[0].toUpperCase() + text.substring(1);
}

/// Utilisateur d'un uid, ou un profil de repli « Compte inconnu ».
AppUser userOrUnknown(BuildContext context, Map<String, AppUser> users, String? uid) =>
    users[uid] ?? AppUser(uid: uid ?? '?', displayName: context.l10n.adminUnknownUser, handle: uid ?? '?');

String roleLabel(AppLocalizations l10n, UserRole role) => switch (role) {
  UserRole.user => l10n.coreRoleUser,
  UserRole.moderator => l10n.coreRoleModerator,
  UserRole.admin => l10n.coreRoleAdmin,
};

String reasonLabel(AppLocalizations l10n, ReportReason reason) => switch (reason) {
  ReportReason.spam => l10n.coreReportReasonSpam,
  ReportReason.inappropriate => l10n.coreReportReasonInappropriate,
  ReportReason.wrongInfo => l10n.coreReportReasonWrongInfo,
  ReportReason.duplicate => l10n.coreReportReasonDuplicate,
  ReportReason.other => l10n.coreReportReasonOther,
};

String targetTypeLabel(AppLocalizations l10n, ReportTargetType? type) => switch (type) {
  null => l10n.adminTypeAll,
  ReportTargetType.post => l10n.adminTypePost,
  ReportTargetType.comment => l10n.adminTypeComment,
  ReportTargetType.spot => l10n.adminTypeSpot,
  ReportTargetType.user => l10n.adminTypeUser,
};

IconData targetTypeIcon(ReportTargetType type) => switch (type) {
  ReportTargetType.post => Icons.image_outlined,
  ReportTargetType.comment => Icons.chat_bubble_outline,
  ReportTargetType.spot => Icons.place_outlined,
  ReportTargetType.user => Icons.person_outline,
};

String fieldLabel(AppLocalizations l10n, String field) => switch (field) {
  'title' => l10n.adminFieldTitle,
  'category' => l10n.adminFieldCategory,
  'address' => l10n.adminFieldAddress,
  'description' => l10n.adminFieldDescription,
  'tags' => l10n.adminFieldTags,
  'location' => l10n.adminFieldLocation,
  _ => field,
};

extension AdminColors on BuildContext {
  /// Couleur d'accent lisible sur fond clair : le jaune de la palette
  /// « ghost » en mode clair est remplacé par le texte (maquette `--primary-ink`).
  Color get primaryInk {
    final c = colors;
    final light = Theme.of(this).brightness == Brightness.light;
    return light && c.primary.computeLuminance() > 0.55 ? c.fg : c.primary;
  }
}
