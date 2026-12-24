import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/background/background_sync.dart';
import 'package:flutteria/core/offline/pending_op.dart';

PendingOp op(String id, {String type = 'create_post', bool failed = false}) => PendingOp(
  id: id,
  type: type,
  payload: const {},
  createdAt: DateTime(2026),
  status: failed ? PendingOpStatus.failed : PendingOpStatus.pending,
);

void main() {
  test('pendingPostIds : seulement les posts encore à envoyer', () {
    expect(pendingPostIds([op('p1'), op('p2', failed: true), op('x', type: 'other')]), {'p1'});
  });

  test('publishedPostIds : sortis de la file = publiés', () {
    final before = {'p1', 'p2', 'p3'};
    // p1 envoyé, p2 toujours en attente (réseau), p3 refusé (reste en failed)
    final after = [op('p2'), op('p3', failed: true)];
    expect(publishedPostIds(before, after), {'p1'});
    expect(publishedPostIds(before, [op('p1'), op('p2'), op('p3')]), isEmpty);
  });
}
