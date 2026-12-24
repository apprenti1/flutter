import '../../l10n/gen/app_localizations.dart';

/// « il y a 3 h » / « 3 h ago » (COM-06), avec [now] injectable pour les tests.
String timeAgo(AppLocalizations l10n, DateTime? date, {DateTime? now}) {
  if (date == null) return l10n.timeNow;
  final minutes = (now ?? DateTime.now()).difference(date).inMinutes;
  if (minutes < 1) return l10n.timeNow;
  if (minutes < 60) return l10n.timeMinutes(minutes);
  if (minutes < 1440) return l10n.timeHours((minutes / 60).round());
  final days = (minutes / 1440).round();
  if (days < 7) return l10n.timeDays(days);
  return l10n.timeWeeks((days / 7).round());
}
