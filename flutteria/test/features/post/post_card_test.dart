import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/features/post/presentation/widgets/caption_text.dart';
import 'package:flutteria/features/post/presentation/widgets/post_action_buttons.dart';
import 'package:flutteria/features/post/presentation/widgets/post_card.dart';
import 'package:flutteria/features/post/presentation/widgets/post_header.dart';
import 'package:flutteria/features/post/presentation/widgets/post_media.dart';
import 'package:flutteria/features/post/presentation/widgets/post_texts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'harness.dart';

void main() {
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(420, 1400);
    view.devicePixelRatio = 1;
  });
  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset());

  testWidgets('carte : auteur, spot cliquable, compteur, note, légende', (tester) async {
    final m = interactionMocks();
    await tester.pumpWidget(testApp(
      baseOverrides(posts: [post('p1')], likes: m.likes, favorites: m.favorites, ratings: m.ratings),
      const SingleChildScrollView(child: PostCard(postId: 'p1')),
    ));
    await tester.pumpAndSettle();
    expect(find.text('lea.explore'), findsWidgets);
    expect(find.text('Rue Dénoyez'), findsWidgets);
    expect(find.text('702 J\'aime'), findsOneWidget);
    expect(find.text('Touchez une étoile pour noter ce spot'), findsOneWidget);
    expect(find.text('Voir le commentaire'), findsOneWidget);
  });

  testWidgets('J\'aime : seuls le bouton et le compteur se reconstruisent (FEED-04)', (tester) async {
    final m = interactionMocks();
    when(() => m.likes.like('p1')).thenAnswer((_) async => const LikeResult(liked: true, likeCount: 703));
    await tester.pumpWidget(testApp(
      baseOverrides(posts: [post('p1')], likes: m.likes, favorites: m.favorites, ratings: m.ratings),
      const SingleChildScrollView(child: PostCard(postId: 'p1')),
    ));
    await tester.pumpAndSettle();

    // Sonde : chaque build d'élément est compté par type de widget.
    final builds = <Type, int>{};
    debugOnRebuildDirtyWidget = (element, _) => builds.update(element.widget.runtimeType, (n) => n + 1, ifAbsent: () => 1);
    addTearDown(() => debugOnRebuildDirtyWidget = null);

    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.descendant(of: find.byType(LikeButton), matching: find.byIcon(Icons.favorite)), findsOneWidget);
    expect(find.text('703 J\'aime'), findsOneWidget);
    expect(builds[LikeButton], greaterThan(0));
    expect(builds[LikeCountText], greaterThan(0));
    for (final type in [PostCard, PostHeader, PostMedia, CaptionText, QuickRateRow, BookmarkButton]) {
      expect(builds[type], isNull, reason: '$type ne doit pas se reconstruire');
    }
    verify(() => m.likes.like('p1')).called(1);
    await tester.pump(const Duration(seconds: 3)); // minuterie optimiste
  });

  testWidgets('double-tap sur le média : J\'aime, jamais de retrait (FEED-11)', (tester) async {
    final m = interactionMocks(liked: true);
    await tester.pumpWidget(testApp(
      baseOverrides(posts: [post('p1')], likes: m.likes, favorites: m.favorites, ratings: m.ratings),
      const SingleChildScrollView(child: PostCard(postId: 'p1')),
    ));
    await tester.pumpAndSettle();
    final media = find.byType(PostMedia);
    await tester.tap(media);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(media);
    await tester.pumpAndSettle();
    verifyNever(() => m.likes.like(any()));
    verifyNever(() => m.likes.unlike(any()));
  });
}
