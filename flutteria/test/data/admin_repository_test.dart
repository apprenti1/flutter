import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/api/api_client.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/data/datasources/collections.dart';
import 'package:flutteria/data/repositories/admin_repository_impl.dart';
import 'package:flutteria/data/repositories/report_repository_impl.dart';
import 'package:flutteria/data/repositories/suggestion_repository_impl.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Back-office : écritures `/admin/**` (ApiClient simulé), lectures Firestore
/// (FakeFirebaseFirestore).
void main() {
  late FakeFirebaseFirestore db;
  late Collections col;
  late List<http.Request> requests;
  late Object? reply;
  late int status;

  ApiClient api() => ApiClient(
    baseUrl: 'https://api.test',
    tokenProvider: () async => 'tok',
    httpClient: MockClient((request) async {
      requests.add(request);
      return http.Response.bytes(utf8.encode(reply == null ? '' : jsonEncode(reply)), status);
    }),
  );

  setUp(() {
    db = FakeFirebaseFirestore();
    col = Collections(db);
    requests = [];
    reply = {'ok': true};
    status = 200;
  });

  group('AdminRepositoryImpl · API', () {
    test('statistiques : indicateurs, activité et top', () async {
      reply = {
        'kpis': {'users': 7, 'spots': 12, 'posts': 20, 'videoPosts': 4, 'openReports': 3, 'pendingSuggestions': 2},
        'activity14d': [
          {'date': '2026-12-10', 'posts': 5, 'users': 1},
        ],
        'topSpots': [
          {'id': 's1', 'title': 'Perchoir', 'postCount': 6, 'ratingCount': 3, 'ratingAverage': 4.5},
        ],
      };
      final stats = await AdminRepositoryImpl(col, api()).fetchStats();
      expect(requests.single.url.path, '/admin/stats');
      expect(stats.users, 7);
      expect(stats.videoPosts, 4);
      expect(stats.activity14d.single.count, 5);
      expect(stats.activity14d.single.users, 1);
      expect(stats.topSpots.single.spotId, 's1');
    });

    test('approuver, refuser avec motif, masquer, réafficher', () async {
      final repo = AdminRepositoryImpl(col, api());
      await repo.approveSuggestion('e1');
      await repo.rejectSuggestion('e2', 'Adresse inexacte');
      await repo.hidePost('p1');
      await repo.unhidePost('p1');
      expect(requests.map((r) => '${r.method} ${r.url.path}'), [
        'POST /admin/suggestions/e1/approve',
        'POST /admin/suggestions/e2/reject',
        'POST /admin/posts/p1/hide',
        'POST /admin/posts/p1/unhide',
      ]);
      expect(jsonDecode(requests[1].body), {'reason': 'Adresse inexacte'});
    });

    test('classer sans suite renvoie le nombre de signalements classés', () async {
      reply = {'dismissed': 2};
      final n = await AdminRepositoryImpl(col, api()).dismissReports(ReportTargetType.post, 'p17');
      expect(n, 2);
      expect(jsonDecode(requests.single.body), {'targetType': 'post', 'targetId': 'p17'});
    });

    test('suspendre, rôle, fusion, réglages', () async {
      final repo = AdminRepositoryImpl(col, api());
      await repo.suspendUser('spam', 'Spam');
      await repo.setRole('lea', UserRole.admin);
      reply = {'into': 's1', 'movedPosts': 3, 'distanceM': 20};
      final merged = await repo.mergeSpots('s10', 's1');
      reply = {'ok': true};
      await repo.updateModerationSettings(const ModerationSettings(autoHideThreshold: 5));
      expect(requests[0].url.path, '/admin/users/spam/suspend');
      expect(jsonDecode(requests[0].body), {'reason': 'Spam'});
      expect(requests[1].method, 'PUT');
      expect(jsonDecode(requests[1].body), {'role': 'admin'});
      expect(jsonDecode(requests[2].body), {'targetId': 's1'});
      expect(merged, const MergeResult(into: 's1', movedPosts: 3));
      expect(requests[3].url.path, '/admin/settings/moderation');
      expect(jsonDecode(requests[3].body), {'autoHideThreshold': 5});
    });

    test('403 du serveur → ForbiddenFailure (modérateur sur une action admin)', () async {
      status = 403;
      reply = {'detail': {'code': 'forbidden_role', 'message': 'Réservé aux admins'}};
      expect(AdminRepositoryImpl(col, api()).setRole('lea', UserRole.admin), throwsA(isA<Failure>()));
    });
  });

  group('lectures Firestore', () {
    test('journal d\'audit du plus récent au plus ancien, filtre de date', () async {
      await col.auditLog.doc('a1').set({'actorId': 'lea', 'action': 'hide_post', 'targetType': 'post', 'targetId': 'p1', 'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1))});
      await col.auditLog.doc('a2').set({'actorId': 'me', 'action': 'suspend_user', 'targetType': 'user', 'targetId': 'spam', 'createdAt': Timestamp.fromDate(DateTime(2026, 12, 20))});
      final repo = AdminRepositoryImpl(col, api());
      expect((await repo.watchAuditLog().first).map((a) => a.id), ['a2', 'a1']);
      expect((await repo.watchAuditLog(since: DateTime(2026, 12, 10)).first).map((a) => a.id), ['a2']);
    });

    test('réglages de modération (3 par défaut)', () async {
      final repo = AdminRepositoryImpl(col, api());
      expect((await repo.watchModerationSettings().first).autoHideThreshold, 3);
      await col.moderationSettings.set({'autoHideThreshold': 5});
      expect((await repo.watchModerationSettings().first).autoHideThreshold, 5);
    });

    test('propositions et signalements : filtre de statut dans l\'app', () async {
      await col.editSuggestions.doc('e1').set({'spotId': 's1', 'authorId': 'tom', 'status': 'pending', 'changes': {}, 'createdAt': Timestamp.fromDate(DateTime(2026, 12, 2))});
      await col.editSuggestions.doc('e2').set({'spotId': 's2', 'authorId': 'nina', 'status': 'approved', 'changes': {}, 'createdAt': Timestamp.fromDate(DateTime(2026, 12, 3))});
      await col.reports.doc('r1').set({'targetType': 'post', 'targetId': 'p1', 'reporterId': 'a', 'reason': 'spam', 'status': 'open', 'createdAt': Timestamp.fromDate(DateTime(2026, 12, 4))});
      final suggestions = SuggestionRepositoryImpl(col, api());
      expect((await suggestions.watchAll().first).map((s) => s.id), ['e2', 'e1']);
      expect((await suggestions.watchAll(status: SuggestionStatus.pending).first).map((s) => s.id), ['e1']);
      final reports = ReportRepositoryImpl(col, api());
      expect((await reports.watchAll().first).single.targetId, 'p1');
    });
  });
}
