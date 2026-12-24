import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/theme/app_theme.dart';
import 'package:flutteria/core/theme/palettes.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/repositories/auth_repository.dart';
import 'package:flutteria/features/auth/presentation/widgets/login_form.dart';
import 'package:flutteria/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuth extends Mock implements AuthRepository {}

void main() {
  late _MockAuth auth;

  setUp(() {
    auth = _MockAuth();
    when(() => auth.signIn(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(auth)],
      child: MaterialApp(
        theme: buildAppTheme(AppPalette.sunset, Brightness.light),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: LoginForm()),
      ),
    ),
  );

  testWidgets('formulaire invalide : erreurs traduites, aucun appel (AUTH-05, AUTH-06)', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Se connecter'));
    await tester.pump();
    expect(find.text('Ce champ est obligatoire'), findsNWidgets(2));
    await tester.enterText(find.byKey(const Key('login-email')), 'alice');
    await tester.enterText(find.byKey(const Key('login-password')), '123');
    await tester.pump();
    expect(find.text('Adresse e-mail invalide'), findsOneWidget);
    expect(find.text('6 caractères minimum'), findsOneWidget);
    verifyNever(() => auth.signIn(email: any(named: 'email'), password: any(named: 'password')));
  });

  testWidgets('formulaire valide : connexion appelée', (tester) async {
    await pump(tester);
    await tester.enterText(find.byKey(const Key('login-email')), ' alice@example.com ');
    await tester.enterText(find.byKey(const Key('login-password')), 'secret123');
    await tester.tap(find.text('Se connecter'));
    await tester.pump();
    verify(() => auth.signIn(email: ' alice@example.com ', password: 'secret123')).called(1);
  });
}
