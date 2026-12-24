import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/core/theme/app_theme.dart';
import 'package:flutteria/core/theme/palettes.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/repositories/conversation_repository.dart';
import 'package:flutteria/features/messages/presentation/widgets/chat_composer.dart';
import 'package:flutteria/features/messages/presentation/widgets/conversation_list.dart';
import 'package:flutteria/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'msg_fixtures.dart';

class _MockRepo extends Mock implements ConversationRepository {}

void main() {
  late _MockRepo repo;

  setUpAll(() => registerFallbackValue(const MessageDraft.text('x')));

  setUp(() {
    repo = _MockRepo();
    when(() => repo.watchConversations('me')).thenAnswer((_) => Stream.value([m3, m1, m2, m4]));
    when(() => repo.send(any(), any())).thenAnswer((_) async => 'x99');
  });

  Future<void> pump(WidgetTester tester, Widget child, {AppUser? me}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conversationRepositoryProvider.overrideWithValue(repo),
          currentUidProvider.overrideWithValue('me'),
          currentUserProvider.overrideWith((ref) => Stream.value(me ?? users['me'])),
          allUsersProvider.overrideWith((ref) => Stream.value(users.values.toList())),
        ],
        child: MaterialApp(
          theme: buildAppTheme(AppPalette.sunset, Brightness.light),
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('liste des conversations (MSG-06, MSG-07)', () {
    Widget list(List<String> opened) => Column(
      children: [
        const ConversationSearchField(),
        Expanded(child: ConversationList(onOpen: opened.add)),
      ],
    );

    testWidgets('noms, aperçus, non lues en gras avec pastille', (tester) async {
      await pump(tester, list([]));
      expect(find.text('Brunch du dimanche 🥐'), findsOneWidget);
      expect(find.text("Sarah : J'ai réservé pour 4 à 11h30"), findsOneWidget);
      expect(find.text('Vous : Avec plaisir 😊'), findsOneWidget);

      FontWeight? weight(String text) => tester.widget<Text>(find.text(text)).style?.fontWeight;
      expect(weight('Léa Martin'), FontWeight.w700); // non lue
      expect(weight('Nina'), FontWeight.w500); // lue
      expect(find.byKey(const ValueKey('dot')), findsNWidgets(3));
    });

    testWidgets('la recherche filtre, puis « Aucune conversation trouvée »', (tester) async {
      await pump(tester, list([]));
      await tester.enterText(find.byType(TextFormField), 'yanis');
      await tester.pumpAndSettle();
      expect(find.text('Yanis B.'), findsOneWidget);
      expect(find.text('Léa Martin'), findsNothing);
      await tester.enterText(find.byType(TextFormField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Aucune conversation trouvée.'), findsOneWidget);
    });

    testWidgets('un tap ouvre la conversation', (tester) async {
      final opened = <String>[];
      await pump(tester, list(opened));
      await tester.tap(find.text('Nina'));
      expect(opened, ['m4']);
    });
  });

  group('saisie (MSG-03, MSG-13, MSG-15)', () {
    const composer = Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [ChatComposer(conversationId: 'm1', desktop: false)],
    );

    IconButton sendButton(WidgetTester tester) =>
        tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.send_rounded));

    testWidgets('Envoyer est désactivé sans texte, puis envoie et vide le champ', (tester) async {
      await pump(tester, composer);
      expect(sendButton(tester).onPressed, isNull);
      await tester.enterText(find.byType(TextField), '  On se retrouve à 18 h ?  ');
      await tester.pump();
      expect(sendButton(tester).onPressed, isNotNull);
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      verify(() => repo.send('m1', const MessageDraft.text('On se retrouve à 18 h ?'))).called(1);
      expect(find.text('On se retrouve à 18 h ?'), findsNothing);
    });

    testWidgets('un emoji rapide part comme message texte', (tester) async {
      await pump(tester, composer);
      await tester.tap(find.text('🔥'));
      await tester.pumpAndSettle();
      verify(() => repo.send('m1', const MessageDraft.text('🔥'))).called(1);
    });

    testWidgets('hors ligne : le texte reste, Réessayer renvoie', (tester) async {
      when(() => repo.send(any(), any())).thenThrow(const NetworkFailure());
      await pump(tester, composer);
      await tester.enterText(find.byType(TextField), 'Salut');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Salut'), findsOneWidget);
      expect(find.textContaining('Message non envoyé'), findsOneWidget);

      when(() => repo.send(any(), any())).thenAnswer((_) async => 'x100');
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Message non envoyé'), findsNothing);
      expect(find.text('Salut'), findsNothing);
    });

    testWidgets('compte suspendu : pas de saisie, message traduit', (tester) async {
      const suspended = AppUser(uid: 'me', displayName: 'Elias', status: UserStatus.suspended);
      await pump(tester, composer, me: suspended);
      expect(find.byType(TextField), findsNothing);
      expect(find.textContaining('suspendu'), findsOneWidget);
    });
  });
}
