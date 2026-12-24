import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/location/location_providers.dart';
import 'package:flutteria/core/offline/offline_providers.dart';
import 'package:flutteria/core/theme/app_theme.dart';
import 'package:flutteria/core/theme/palettes.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/features/create/presentation/providers/create_providers.dart';
import 'package:flutteria/features/create/presentation/widgets/new_spot_form.dart';
import 'package:flutteria/features/create/presentation/widgets/step_caption.dart';
import 'package:flutteria/features/create/presentation/widgets/step_spot.dart';
import 'package:flutteria/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/fixtures.dart';

/// Tests de widgets des formulaires de l'assistant (barème : « widgets :
/// formulaires ») : validation en temps réel du nouveau spot, anti-doublon,
/// compteur de la légende.
void main() {
  final near = spotAt('near', 48.8677, 2.3636).copyWith(title: 'Place de la République', address: 'Paris 3e');

  Future<ProviderContainer> pump(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(390 * 3, 1400 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        allSpotsProvider.overrideWithValue(AsyncData([near])),
        spotsByIdProvider.overrideWithValue({'near': near}),
        currentLocationProvider.overrideWith((ref) async => const UserLocation(republique, isFallback: false)),
        isOnlineProvider.overrideWithValue(true),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(AppPalette.sunset, Brightness.light),
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      ),
    );
    return container;
  }

  testWidgets('nouveau spot : nom validé en temps réel avec compteur', (tester) async {
    await pump(tester, const NewSpotFormView());
    expect(find.text('0/80'), findsOneWidget);
    expect(find.text('Le nom doit faire au moins 3 caractères.'), findsNothing); // pas encore touché

    await tester.enterText(find.byKey(const Key('create-spot-title')), 'Ca');
    await tester.pump();
    expect(find.text('2/80'), findsOneWidget);
    expect(find.text('Le nom doit faire au moins 3 caractères.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('create-spot-title')), 'Canal');
    await tester.pump();
    expect(find.text('Le nom doit faire au moins 3 caractères.'), findsNothing);

    await tester.enterText(find.byKey(const Key('create-spot-title')), 'a' * 81);
    await tester.pump();
    expect(find.text('Le nom ne doit pas dépasser 80 caractères.'), findsOneWidget);
    expect(find.textContaining('À compléter : nom, catégorie, position'), findsOneWidget);
  });

  testWidgets('nouveau spot : catégorie, tags et récapitulatif « Spot prêt »', (tester) async {
    final container = await pump(tester, const NewSpotFormView());
    await tester.enterText(find.byKey(const Key('create-spot-title')), 'Belvédère du canal');
    await tester.tap(find.text('Point de vue'));
    await tester.enterText(find.byKey(const Key('create-tag-input')), '#RoofTop ');
    await tester.pump();
    expect(find.text('#rooftop'), findsOneWidget);
    expect(find.text('1/10'), findsOneWidget);
    expect(container.read(createPostProvider).newSpot.category, Category.viewpoint);

    container
        .read(createPostProvider.notifier)
        .pickAddress(const Place(label: 'Quai de Valmy, Paris', lat: 48.8722, lng: 2.3650));
    await tester.pumpAndSettle();
    expect(find.text('Quai de Valmy, Paris'), findsOneWidget);
    expect(find.text('Spot prêt'), findsOneWidget);
  });

  testWidgets('anti-doublon : « Ce spot existe peut-être déjà » puis « Utiliser ce spot »', (tester) async {
    final container = await pump(tester, const StepSpot());
    final notifier = container.read(createPostProvider.notifier)..startNewSpot();
    await tester.pumpAndSettle();
    notifier.pickAddress(const Place(label: 'Place de la République', lat: 48.8674, lng: 2.3636));
    await tester.pumpAndSettle();
    expect(find.text('Ce spot existe peut-être déjà'), findsOneWidget);
    expect(find.text('à 33 m de la position choisie'), findsOneWidget);

    await tester.tap(find.text('Utiliser ce spot'));
    await tester.pumpAndSettle();
    expect(find.text('Spot sélectionné'), findsOneWidget);
    expect(container.read(createPostProvider).selectedSpotId, 'near');
  });

  testWidgets('anti-doublon ignoré : « Non, c\'est un autre lieu »', (tester) async {
    final container = await pump(tester, const NewSpotFormView());
    container
        .read(createPostProvider.notifier)
        .pickAddress(const Place(label: 'Place de la République', lat: 48.8674, lng: 2.3636));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text("Non, c'est un autre lieu"));
    await tester.tap(find.text("Non, c'est un autre lieu"));
    await tester.pumpAndSettle();
    expect(find.text('Ce spot existe peut-être déjà'), findsNothing);
  });

  testWidgets('légende : compteur en direct et erreur au-delà de 2200', (tester) async {
    final container = await pump(tester, const CaptionField());
    expect(find.text('0/2\u202f200'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('create-caption')), 'Golden hour #paris');
    await tester.pump();
    expect(find.text('18/2\u202f200'), findsOneWidget);
    expect(container.read(createPostProvider).caption, 'Golden hour #paris');
    expect(find.text('La légende ne doit pas dépasser 2200 caractères.'), findsNothing);

    await tester.enterText(find.byKey(const Key('create-caption')), 'x' * 2201);
    await tester.pump();
    expect(find.text('2\u202f201/2\u202f200'), findsOneWidget);
    expect(find.text('La légende ne doit pas dépasser 2200 caractères.'), findsOneWidget);
  });
}
