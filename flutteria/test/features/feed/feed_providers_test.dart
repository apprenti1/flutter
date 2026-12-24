import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/features/create/data/create_post_payload.dart';
import 'package:flutteria/core/offline/offline_providers.dart';
import 'package:flutteria/core/offline/pending_op.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/features/feed/presentation/providers/feed_providers.dart';

import '../post/harness.dart';

void main() {
  final posts = [
    post('p11', spotId: 's1', at: DateTime(2026, 12, 10, 12)),
    post('p5', spotId: 's2', at: DateTime(2026, 12, 9), video: true),
    post('p2', spotId: 's1', at: DateTime(2026, 12, 8)),
  ];

  ProviderContainer make({List<PendingOp> pending = const []}) {
    final c = ProviderContainer(overrides: baseOverrides(posts: posts, pending: pending));
    addTearDown(c.dispose);
    return c;
  }

  Future<List<String>> ids(ProviderContainer c, Provider<AsyncValue<PostIds>> p) async {
    c.listen(p, (_, _) {});
    await c.read(postsFeedProvider.future);
    c.listen(allSpotsIncludingMergedProvider, (_, _) {});
    await c.read(allSpotsIncludingMergedProvider.future);
    await Future<void>.delayed(Duration.zero);
    return c.read(p).requireValue.ids;
  }

  test('fil : ordre du flux Firestore (FEED-08)', () async {
    expect(await ids(make(), feedPostIdsProvider), ['p11', 'p5', 'p2']);
  });

  test('filtre de catégorie : catégorie du SPOT du post, re-toucher retire le filtre', () async {
    final c = make();
    c.read(feedCategoryProvider.notifier).toggle(Category.cafe);
    expect(await ids(c, feedPostIdsProvider), ['p5']);
    c.read(feedCategoryProvider.notifier).toggle(Category.cafe);
    expect(c.read(feedCategoryProvider), isNull);
    expect(c.read(feedPostIdsProvider).requireValue.ids, ['p11', 'p5', 'p2']);
  });

  test('posts en attente d\'envoi en tête du fil (OFF-10)', () async {
    final op = PendingOp(
      id: 'p-off',
      type: 'create_post',
      createdAt: DateTime(2026, 12, 24),
      payload: const CreatePostPayload(postId: 'p-off', spotId: 's2', spotTitle: 'Spot', media: []).toJson(),
    );
    final c = make(pending: [op]);
    c.listen(pendingOpsProvider, (_, _) {});
    await c.read(pendingOpsProvider.future);
    expect((await ids(c, feedPostIdsProvider)).first, 'p-off');
  });

  test('Immersif : posts avec vidéo d\'abord, puis les plus récents', () async {
    expect(await ids(make(), immersivePostIdsProvider), ['p5', 'p11', 'p2']);
  });

  test('PostIds : égalité par valeur (la liste ne se reconstruit pas pour un J\'aime)', () {
    expect(const PostIds(['a', 'b']), const PostIds(['a', 'b']));
    expect(const PostIds(['a', 'b']) == const PostIds(['b', 'a']), isFalse);
  });
}
