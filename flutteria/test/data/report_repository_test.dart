import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/api/api_client.dart';
import 'package:flutteria/data/datasources/collections.dart';
import 'package:flutteria/data/repositories/report_repository_impl.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements ApiClient {}

void main() {
  late _MockApi api;
  late ReportRepositoryImpl repo;

  setUp(() {
    api = _MockApi();
    repo = ReportRepositoryImpl(Collections(FakeFirebaseFirestore()), api);
  });

  test('report : POST /reports avec le corps de MOD-08', () async {
    when(() => api.post(any(), body: any(named: 'body'))).thenAnswer((_) async => {'id': 'comment_c1_me', 'autoHidden': false});
    const draft = ReportDraft(
      targetType: ReportTargetType.comment,
      targetId: 'c1',
      postId: 'p1',
      reason: ReportReason.wrongInfo,
      details: 'faux',
    );
    final result = await repo.report(draft);
    expect(result, const ReportResult(id: 'comment_c1_me'));
    verify(() => api.post('/reports', body: {
      'targetType': 'comment',
      'targetId': 'c1',
      'postId': 'p1',
      'reason': 'wrong_info',
      'details': 'faux',
    })).called(1);
  });

  test('report : masquage automatique signalé par le serveur (MOD-10)', () async {
    when(() => api.post(any(), body: any(named: 'body'))).thenAnswer((_) async => {'id': 'post_p3_me', 'autoHidden': true});
    final result = await repo.report(const ReportDraft(targetType: ReportTargetType.post, targetId: 'p3', reason: ReportReason.spam));
    expect(result.autoHidden, isTrue);
  });
}
