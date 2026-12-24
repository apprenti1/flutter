import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/location/location_providers.dart';
import 'package:flutteria/core/theme/app_theme.dart';
import 'package:flutteria/core/theme/palettes.dart';
import 'package:flutteria/features/map/presentation/widgets/map_pins.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Place de la République : ma position dans les tests.
const testMe = GeoPosition(48.8674, 2.3636);

/// Monte [child] dans une app minimale (thème, FR) avec les overrides
/// communs : pas de tuiles réseau, position fixe.
Future<void> pumpZoneB(
  WidgetTester tester,
  Widget child, {
  required List<Override> overrides,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mapTilesEnabledProvider.overrideWithValue(false),
        currentLocationProvider.overrideWith((ref) async => const UserLocation(testMe, isFallback: false)),
        ...overrides,
      ],
      child: MaterialApp(
        theme: buildAppTheme(AppPalette.sunset, Brightness.light),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
}
