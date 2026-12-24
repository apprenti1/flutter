import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/repositories/admin_repository.dart';
import 'package:flutteria/domain/repositories/report_repository.dart';
import 'package:flutteria/domain/repositories/suggestion_repository.dart';
import 'package:flutteria/features/admin/presentation/providers/admin_actions.dart';
import 'package:flutteria/features/admin/presentation/providers/admin_filters.dart';
import 'package:flutteria/features/admin/presentation/providers/admin_providers.dart';
import 'package:mocktail/mocktail.dart';

class _Reports extends Mock implements ReportRepository {}

class _Suggestions extends Mock implements SuggestionRepository {}

class _Admin extends Mock implements AdminRepository {}

void main() {
  late _Reports reports;
  late _Suggestions suggestions;
  late _Admin admin;

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [
        reportRepositoryProvider.overrideWithValue(reports),
        suggestionRepositoryProvider.overrideWithValue(suggestions),
        adminRepositoryProvider.overrideWithValue(admin),
        adminClockProvider.overrideWithValue(() => DateTime(2026, 12, 10, 12)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    reports = _Reports();
    suggestions = _Suggestions();
    admin = _Admin();
    when(() => reports.watchAll()).thenAnswer(
      (_) => Stream.value([
        Report(id: 'r1', targetType: ReportTargetType.post, targetId: 'p17', reporterId: 'sarah', reason: ReportReason.spam, createdAt: DateTime(2026, 12, 9)),
        Report(id: 'r2', targetType: ReportTargetType.post, targetId: 'p17', reporterId: 'tom', reason: ReportReason.inappropriate, createdAt: DateTime(2026, 12, 9, 1)),
        Report(id: 'r5', targetType: ReportTargetType.user, targetId: 'spam', reporterId: 'me', reason: ReportReason.spam, status: ReportStatus.resolved, createdAt: DateTime(2026, 12, 1)),
      ]),
    );
    when(() => suggestions.watchAll()).thenAnswer(
      (_) => Stream.value([
        EditSuggestion(id: 'e1', spotId: 's2', authorId: 'tom', changes: const {}, createdAt: DateTime(2026, 12, 7)),
        EditSuggestion(id: 'e2', spotId: 's3', authorId: 'nina', changes: const {}, createdAt: DateTime(2026, 12, 10)),
        const EditSuggestion(id: 'e4', spotId: 's3', authorId: 'nina', changes: {}, status: SuggestionStatus.approved),
      ]),
    );
  });

  test('pastilles : cibles signalées ouvertes, propositions en attente et en retard', () async {
    final c = container();
    c.listen(reportGroupsProvider, (_, _) {});
    c.listen(pendingSuggestionsCountProvider, (_, _) {});
    await c.read(adminReportsProvider.future);
    await c.read(adminSuggestionsProvider.future);
    final groups = c.read(reportGroupsProvider).requireValue;
    expect(groups.map((g) => g.key), ['post:p17', 'user:spam']);
    expect(groups.first.reports.map((r) => r.id), ['r2', 'r1']);
    expect(c.read(openReportGroupsCountProvider), 1);
    expect(c.read(pendingSuggestionsCountProvider), 2);
    expect(c.read(overdueSuggestionsCountProvider), 1);
  });

  test('table : clic sur un en-tête trie, second clic inverse, page remise à 1', () {
    final c = container();
    final n = c.read(tableQueryProvider('spots').notifier);
    expect(c.read(tableQueryProvider('spots')).sortKey, 'created');
    n.setPage(2);
    n.sortBy('name', numeric: false);
    expect(c.read(tableQueryProvider('spots')).ascending, isTrue);
    expect(c.read(tableQueryProvider('spots')).page, 1);
    n.sortBy('name', numeric: false);
    expect(c.read(tableQueryProvider('spots')).ascending, isFalse);
    n.sortBy('posts', numeric: true);
    expect(c.read(tableQueryProvider('spots')).ascending, isFalse, reason: 'nombres : décroissant d\'abord');
    n.setFilter('cat', 'cafe');
    expect(c.read(tableQueryProvider('spots')).filter('cat'), 'cafe');
    expect(c.read(tableQueryProvider('posts')).filter('cat'), 'all', reason: 'une table = un état');
  });

  test('graphique : au moins une série reste visible', () {
    final c = container();
    final n = c.read(chartHiddenSeriesProvider.notifier);
    n.toggle('posts');
    expect(c.read(chartHiddenSeriesProvider), {'posts'});
    n.toggle('users');
    expect(c.read(chartHiddenSeriesProvider), {'posts'});
    n.toggle('posts');
    expect(c.read(chartHiddenSeriesProvider), isEmpty);
  });

  test('approuver : API appelée, notification à l\'auteur enregistrée', () async {
    when(() => admin.approveSuggestion('e1')).thenAnswer((_) async {});
    when(() => admin.fetchStats()).thenAnswer((_) async => const AdminStats());
    final c = container();
    await c.read(adminActionsProvider).approveSuggestion(
      const EditSuggestion(id: 'e1', spotId: 's2', authorId: 'tom', changes: {}),
    );
    verify(() => admin.approveSuggestion('e1')).called(1);
    final sent = c.read(sentNotificationsProvider).single;
    expect((sent.recipientId, sent.type, sent.spotId), ('tom', 'edit_approved', 's2'));
  });
}
