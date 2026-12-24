import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/theme/app_theme.dart';
import 'package:flutteria/core/theme/palettes.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/repositories/admin_repository.dart';
import 'package:flutteria/features/admin/presentation/providers/admin_providers.dart';
import 'package:flutteria/features/admin/presentation/widgets/dashboard/kpi_grid.dart';
import 'package:flutteria/features/admin/presentation/widgets/suggestions/suggestion_card.dart';
import 'package:flutteria/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Admin extends Mock implements AdminRepository {}

final l10n = lookupAppLocalizations(const Locale('fr'));

const spot = Spot(
  id: 's2',
  title: 'Café Loustic',
  category: Category.cafe,
  address: '12 rue Oberkampf',
  location: GeoPosition(48.864, 2.357),
  authorId: 'me',
);

const tom = AppUser(uid: 'tom', displayName: 'Tom', handle: 'tom');

final suggestion = EditSuggestion(
  id: 'e1',
  spotId: 's2',
  authorId: 'tom',
  changes: const {'address': FieldChange(from: '12 rue Oberkampf', to: '14 rue Oberkampf')},
  reason: 'Le numéro est faux',
  createdAt: DateTime(2026, 12, 10, 9),
);

void main() {
  late _Admin admin;

  setUp(() {
    admin = _Admin();
    when(() => admin.fetchStats()).thenAnswer(
      (_) async => const AdminStats(users: 7, spots: 12, posts: 20, videoPosts: 4, openReports: 3, pendingSuggestions: 1),
    );
    when(() => admin.approveSuggestion(any())).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminRepositoryProvider.overrideWithValue(admin),
          adminClockProvider.overrideWithValue(() => DateTime(2026, 12, 10, 12)),
          allUsersProvider.overrideWith((ref) => Stream.value(const [tom])),
          allSpotsIncludingMergedProvider.overrideWith((ref) => Stream.value(const [spot])),
          adminPostsProvider.overrideWith((ref) => Stream.value(const <Post>[])),
          adminReportsProvider.overrideWith((ref) => Stream.value(const <Report>[])),
          adminSuggestionsProvider.overrideWith((ref) => Stream.value([suggestion])),
        ],
        child: MaterialApp(
          theme: buildAppTheme(AppPalette.sunset, Brightness.light),
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tableau de bord : les 6 indicateurs de /admin/stats (BO-02)', (tester) async {
    await pump(tester, const KpiGrid());
    for (final label in [l10n.adminKpiUsers, l10n.adminKpiSpots, l10n.adminKpiPosts, l10n.adminKpiVideos, l10n.adminKpiReports, l10n.adminKpiSuggestions]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('7'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    verify(() => admin.fetchStats()).called(1);
  });

  testWidgets('proposition : diff champ par champ puis approbation (BO-05)', (tester) async {
    await pump(tester, SuggestionCard(suggestion: suggestion));
    expect(find.text('Café Loustic'), findsOneWidget);
    expect(find.text(l10n.adminFieldAddress.toUpperCase()), findsOneWidget);
    expect(find.text(l10n.adminSugBefore.toUpperCase()), findsOneWidget);
    expect(find.text(l10n.adminSugAfter.toUpperCase()), findsOneWidget);
    // Diff : seule la partie changée est mise en évidence.
    expect(find.textContaining('rue Oberkampf', findRichText: true), findsNWidgets(2));
    expect(find.textContaining('Le numéro est faux', findRichText: true), findsOneWidget);

    await tester.tap(find.text(l10n.adminSugApprove));
    await tester.pumpAndSettle();
    verify(() => admin.approveSuggestion('e1')).called(1);
    expect(find.text(l10n.adminSugToastApproved('Café Loustic', 'tom')), findsOneWidget);
  });

  testWidgets('proposition : refuser exige un motif (MOD-05)', (tester) async {
    when(() => admin.rejectSuggestion(any(), any())).thenAnswer((_) async {});
    await pump(tester, SuggestionCard(suggestion: suggestion));
    await tester.tap(find.text(l10n.adminSugReject));
    await tester.pumpAndSettle();
    final confirm = find.descendant(of: find.byType(Dialog), matching: find.text(l10n.adminSugReject));
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    verifyNever(() => admin.rejectSuggestion(any(), any()));
    await tester.tap(find.text(l10n.adminPresetInaccurate));
    await tester.pump();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    verify(() => admin.rejectSuggestion('e1', l10n.adminPresetInaccurate)).called(1);
  });
}
