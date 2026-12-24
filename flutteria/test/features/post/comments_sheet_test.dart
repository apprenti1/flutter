import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/features/post/presentation/widgets/comments_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'harness.dart';

void main() {
  final comments = [
    Comment(id: 'c1', postId: 'p1', text: 'Faut que j\'y retourne', authorId: 'me', authorName: 'elias', createdAt: DateTime(2026, 12, 10, 9)),
    Comment(id: 'c2', postId: 'p1', text: 'Superbe', authorId: 'lea', authorName: 'lea.explore', createdAt: DateTime(2026, 12, 10, 10)),
  ];

  Future<MockCommentRepository> pump(WidgetTester tester, List<Comment> list) async {
    final repo = MockCommentRepository();
    when(() => repo.watch('p1')).thenAnswer((_) => Stream.value(list));
    when(() => repo.add(any(), any())).thenAnswer((_) async => 'c3');
    await tester.pumpWidget(testApp(
      baseOverrides(posts: [post('p1', comments: list.length)], comments: repo),
      const CommentsSheet(postId: 'p1'),
    ));
    await tester.pumpAndSettle();
    return repo;
  }

  testWidgets('liste, titre et actions : Supprimer le sien, Signaler celui des autres', (tester) async {
    await pump(tester, comments);
    expect(find.text('Commentaires (2)'), findsOneWidget);
    expect(find.text('Faut que j\'y retourne'), findsOneWidget);
    expect(find.text('Superbe'), findsOneWidget);
    // Je suis l'auteur de c1 : « Supprimer » ; c2 est de Léa (auteur du post) : « Signaler ».
    expect(find.text('Supprimer'), findsOneWidget);
    expect(find.text('Signaler'), findsOneWidget);
  });

  testWidgets('état vide', (tester) async {
    await pump(tester, const []);
    expect(find.textContaining('Aucun commentaire'), findsOneWidget);
  });

  testWidgets('Publier : désactivé si vide, envoie le texte trimé puis vide le champ (COM-07)', (tester) async {
    final repo = await pump(tester, comments);
    final publish = find.widgetWithText(TextButton, 'Publier');
    expect(tester.widget<TextButton>(publish).onPressed, isNull);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(tester.widget<TextButton>(publish).onPressed, isNull);
    await tester.enterText(find.byType(TextField), '  Magnifique  ');
    await tester.pump();
    await tester.tap(publish);
    await tester.pumpAndSettle();
    verify(() => repo.add('p1', 'Magnifique')).called(1);
    expect(find.text('  Magnifique  '), findsNothing);
  });

  testWidgets('Répondre préremplit @pseudo et les emojis s\'ajoutent', (tester) async {
    await pump(tester, comments);
    await tester.tap(find.text('Répondre').last);
    await tester.pump();
    await tester.tap(find.text('🔥'));
    await tester.pump();
    expect(find.text('@lea.explore 🔥'), findsOneWidget);
  });
}
