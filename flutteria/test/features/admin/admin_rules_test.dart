import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/features/admin/domain/admin_rules.dart';

Report report(String id, ReportTargetType type, String target, {ReportStatus status = ReportStatus.open, String reporter = 'a', int day = 1}) =>
    Report(id: id, targetType: type, targetId: target, reporterId: reporter, reason: ReportReason.spam, status: status, createdAt: DateTime(2026, 12, day));

void main() {
  group('signalements regroupés par cible (MOD-11)', () {
    final reports = [
      report('r1', ReportTargetType.post, 'p17', reporter: 'sarah', day: 5),
      report('r2', ReportTargetType.post, 'p17', reporter: 'tom', day: 6),
      report('r3', ReportTargetType.spot, 's10', day: 7),
      report('r4', ReportTargetType.comment, 'c8', status: ReportStatus.dismissed, day: 9),
    ];

    test('un groupe par cible, ouverts d\'abord puis le plus récent', () {
      final groups = groupReports(reports);
      expect(groups.map((g) => g.key), ['spot:s10', 'post:p17', 'comment:c8']);
      final post = groups[1];
      expect(post.reports.map((r) => r.id), ['r2', 'r1']);
      expect(post.openCount, 2);
      expect(post.openReporters, 2);
      expect(groups.last.isOpen, isFalse);
    });

    test('filtre par onglet et par type', () {
      final groups = groupReports(reports);
      expect(filterGroups(groups, ReportTab.open, null).length, 2);
      expect(filterGroups(groups, ReportTab.closed, null).single.targetId, 'c8');
      expect(filterGroups(groups, ReportTab.all, ReportTargetType.post).single.targetId, 'p17');
    });

    test('posts qui atteindraient le seuil de masquage (MOD-18)', () {
      final groups = groupReports(reports);
      final posts = {'p17': const Post(id: 'p17', spotId: 's1', authorId: 'nina', media: [])};
      expect(postsReachingThreshold(groups, posts, 2), 1);
      expect(postsReachingThreshold(groups, posts, 3), 0);
      expect(postsReachingThreshold(groups, posts, 0), 0, reason: '0 = désactivé');
    });
  });

  group('propositions', () {
    test('diff de texte : préfixe et suffixe communs gardés', () {
      final d = textDiff('12 rue Oberkampf', '14 rue Oberkampf');
      expect([d.prefix, d.removed, d.inserted, d.suffix], ['1', '2', '4', ' rue Oberkampf']);
      final same = textDiff('abc', 'abc');
      expect([same.removed, same.inserted], ['', '']);
    });

    test('plus de 48 h en attente → en retard (décision 13)', () {
      final now = DateTime(2026, 12, 10, 12);
      EditSuggestion s(int hours, [SuggestionStatus st = SuggestionStatus.pending]) =>
          EditSuggestion(id: 'e', spotId: 's', authorId: 'u', changes: const {}, status: st, createdAt: now.subtract(Duration(hours: hours)));
      expect(isOverdue(s(49), now), isTrue);
      expect(isOverdue(s(47), now), isFalse);
      expect(isOverdue(s(72, SuggestionStatus.approved), now), isFalse);
    });

    test('la fiche a changé depuis la proposition', () {
      const spot = Spot(id: 's2', title: 'Café', category: Category.cafe, address: '14 rue', location: GeoPosition(48.86, 2.35), authorId: 'me');
      expect(isStale(spot, 'address', '12 rue'), isTrue);
      expect(isStale(spot, 'address', '14 rue'), isFalse);
      expect(isStale(spot, 'location', {'lat': 48.86, 'lng': 2.35}), isFalse);
    });
  });

  group('tables', () {
    test('tri texte sans accents puis pagination par 8', () {
      final sorted = sortedBy(['Élise', 'bob', 'Alice'], (s) => s, ascending: true);
      expect(sorted, ['Alice', 'bob', 'Élise']);
      final page = paginate(List.generate(12, (i) => i), 2);
      expect(page.rows, [8, 9, 10, 11]);
      expect(page.pageCount, 2);
      expect(paginate(const <int>[], 3).page, 1);
    });

    test('recherche : tous les mots, sans @ ni accents', () {
      expect(matchesQuery('@lea', ['Léa Martin', 'lea']), isTrue);
      expect(matchesQuery('cafe loustic', ['Café Loustic']), isTrue);
      expect(matchesQuery('rooftop', ['Café']), isFalse);
    });
  });

  group('tableau de bord', () {
    test('tendance : fenêtre courante contre fenêtre précédente', () {
      final now = DateTime(2026, 12, 20);
      final dates = [now.subtract(const Duration(days: 1)), now.subtract(const Duration(days: 2)), now.subtract(const Duration(days: 10))];
      expect(trendPercent(dates, 7, now), 100);
      expect(trendPercent(const [], 7, now), 0);
    });

    test('axe arrondi', () {
      expect(niceMax(5), 8);
      expect(niceMax(130), 140);
    });
  });

  group('spots et réglages', () {
    test('seuls les champs modifiés sont envoyés (SPOT-21)', () {
      const orig = SpotDraft(id: 's1', title: 'Café', category: Category.cafe, address: '1 rue', location: GeoPosition(1, 2), tags: ['a']);
      const draft = SpotDraft(id: 's1', title: ' Café Loustic ', category: Category.cafe, address: '1 rue', location: GeoPosition(1, 2.001), tags: ['a', 'b']);
      expect(spotChanges(orig, orig), isEmpty);
      expect(spotChanges(orig, draft), {
        'title': 'Café Loustic',
        'location': {'lat': 1.0, 'lng': 2.001},
        'tags': ['a', 'b'],
      });
    });

    test('seuil : entier de 0 à 20', () {
      expect(parseThreshold('5'), 5);
      expect(parseThreshold('0'), 0);
      expect(parseThreshold('21'), isNull);
      expect(parseThreshold('abc'), isNull);
    });

    test('journal : type d\'action et période', () {
      expect(auditKindOf('suspend_user'), AuditKind.users);
      expect(auditKindOf('approve_edit'), AuditKind.suggestions);
      final now = DateTime(2026, 12, 20, 15);
      expect(inPeriod(DateTime(2026, 12, 20, 9), AuditPeriod.today, now), isTrue);
      expect(inPeriod(DateTime(2026, 12, 10), AuditPeriod.week, now), isFalse);
      expect(csvLine(['a"b', null]), '"a""b";""');
    });
  });
}
