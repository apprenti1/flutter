import '../../domain/usecases/format.dart';
import '../../l10n/gen/app_localizations.dart';

/// « à 1,1 km » / « à 413 m » (GEO-05).
String distanceText(AppLocalizations l10n, double km) {
  final d = formatDistance(km, l10n.localeName);
  return d.meters ? l10n.coreDistanceM(int.parse(d.value)) : l10n.coreDistanceKm(d.value);
}
