import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/utils/distance_text.dart';
import 'package:flutteria/core/utils/time_ago.dart';
import 'package:flutteria/l10n/gen/app_localizations_en.dart';
import 'package:flutteria/l10n/gen/app_localizations_fr.dart';

void main() {
  final fr = AppLocalizationsFr();
  final en = AppLocalizationsEn();
  final now = DateTime(2026, 12, 10, 12);

  test('timeAgo (COM-06)', () {
    expect(timeAgo(fr, now, now: now), 'à l\'instant');
    expect(timeAgo(fr, now.subtract(const Duration(minutes: 5)), now: now), 'il y a 5 min');
    expect(timeAgo(fr, now.subtract(const Duration(hours: 4)), now: now), 'il y a 4 h');
    expect(timeAgo(en, now.subtract(const Duration(days: 9)), now: now), '1 w ago');
    expect(timeAgo(fr, now.subtract(const Duration(days: 2)), now: now), 'il y a 2 j');
  });

  test('distanceText (GEO-05)', () {
    expect(distanceText(fr, 1.12), 'à 1,1 km');
    expect(distanceText(en, 1.12), '1.1 km away');
    expect(distanceText(fr, 0.413), 'à 413 m');
  });
}
