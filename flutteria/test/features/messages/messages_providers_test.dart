import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/data/providers.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/domain/repositories/conversation_repository.dart';
import 'package:flutteria/features/messages/domain/message_rules.dart';
import 'package:flutteria/features/messages/presentation/providers/messages_providers.dart';
import 'package:flutteria/features/messages/presentation/providers/new_conversation_provider.dart';
import 'package:mocktail/mocktail.dart';

import 'msg_fixtures.dart';

class _MockRepo extends Mock implements ConversationRepository {}

void main() {
  late _MockRepo repo;
  late StreamController<Conversation?> conv;

  setUpAll(() => registerFallbackValue(const MessageDraft.text('x')));

  setUp(() {
    repo = _MockRepo();
    conv = StreamController<Conversation?>.broadcast();
    when(() => repo.watchConversations('me')).thenAnswer((_) => Stream.value([m1, m2, m3, m4]));
    when(() => repo.watchConversation(any())).thenAnswer((_) => conv.stream);
    when(() => repo.markRead(any())).thenAnswer((_) async {});
    when(() => repo.send(any(), any())).thenAnswer((_) async => 'x99');
    when(() => repo.create(any(), name: any(named: 'name'))).thenAnswer((_) async => 'dm_lea_me');
  });

  tearDown(() => conv.close());

  ProviderContainer container() {
    final c = ProviderContainer(overrides: [
      conversationRepositoryProvider.overrideWithValue(repo),
      currentUidProvider.overrideWithValue('me'),
      allUsersProvider.overrideWith((ref) => Stream.value(users.values.toList())),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  test('pastille Messages = 3 conversations non lues (MSG-07)', () async {
    final c = container();
    // Riverpod 3 met en pause un provider sans auditeur : on l'écoute.
    c.listen(unreadConversationsCountProvider, (_, _) {});
    await c.read(myConversationsProvider.future);
    expect(c.read(unreadConversationsCountProvider), 3);
  });

  test('la recherche filtre la liste (MSG-06)', () async {
    final c = container();
    c.listen(filteredConversationsProvider, (_, _) {});
    await c.read(myConversationsProvider.future);
    await c.read(allUsersProvider.future);
    c.read(conversationQueryProvider.notifier).set('brunch');
    expect(c.read(filteredConversationsProvider).value!.map((x) => x.id), ['m3']);
    c.read(conversationQueryProvider.notifier).set('');
    expect(c.read(filteredConversationsProvider).value, hasLength(4));
  });

  test('ouvrir une conversation non lue appelle markRead une seule fois (MSG-09)', () async {
    final c = container();
    c.listen(autoMarkReadProvider('m1'), (_, _) {});
    conv.add(m1); // non lue : x4 de lea après mon passage
    await pumpEventQueue();
    conv.add(m1); // même dernier message : pas de deuxième appel
    await pumpEventQueue();
    verify(() => repo.markRead('m1')).called(1);

    // Lue (lastReadAt avancé par l'API) : rien de plus.
    conv.add(m1.copyWith(lastReadAt: {...m1.lastReadAt, 'me': utc('2026-12-10T09:11:00Z')}));
    await pumpEventQueue();
    verifyNever(() => repo.markRead('m1'));
  });

  test('conversation déjà lue : pas d\'appel', () async {
    final c = container();
    c.listen(autoMarkReadProvider('m4'), (_, _) {});
    conv.add(m4);
    await pumpEventQueue();
    verifyNever(() => repo.markRead(any()));
  });

  group('ChatSender (MSG-15)', () {
    test('succès → AsyncData', () async {
      final c = container();
      final sub = c.listen(chatSenderProvider('m1'), (_, _) {});
      expect(await c.read(chatSenderProvider('m1').notifier).send(const MessageDraft.text('Salut')), isTrue);
      expect(sub.read(), isA<AsyncData<void>>());
      verify(() => repo.send('m1', const MessageDraft.text('Salut'))).called(1);
    });

    test('hors ligne → AsyncError, puis Réessayer renvoie le même message', () async {
      when(() => repo.send(any(), any())).thenThrow(const NetworkFailure());
      final c = container();
      final sub = c.listen(chatSenderProvider('m1'), (_, _) {});
      final sender = c.read(chatSenderProvider('m1').notifier);
      expect(await sender.send(const MessageDraft.text('Salut')), isFalse);
      expect(sub.read().error, isA<NetworkFailure>());
      expect(sender.lastFailed, const MessageDraft.text('Salut'));

      when(() => repo.send(any(), any())).thenAnswer((_) async => 'x100');
      expect(await sender.retry(), isTrue);
      expect(sub.read().hasError, isFalse);
      expect(sender.lastFailed, isNull);
    });
  });

  group('Nouvelle conversation (MSG-12)', () {
    test('1 personne → 1-à-1 sans nom', () async {
      final c = container();
      c.listen(newConversationProvider, (_, _) {});
      final n = c.read(newConversationProvider.notifier);
      expect(c.read(newConversationProvider).error, NewConversationError.noneSelected);
      n.toggle('lea');
      expect(c.read(newConversationProvider).canSubmit, isTrue);
      expect(await n.submit(), 'dm_lea_me');
      verify(() => repo.create(['lea'], name: null)).called(1);
    });

    test('2 personnes → nom de groupe obligatoire', () async {
      when(() => repo.create(any(), name: any(named: 'name'))).thenAnswer((_) async => 'g1');
      final c = container();
      c.listen(newConversationProvider, (_, _) {});
      final n = c.read(newConversationProvider.notifier)
        ..toggle('sarah')
        ..toggle('tom');
      expect(c.read(newConversationProvider).error, NewConversationError.nameRequired);
      expect(await n.submit(), isNull);
      n.setName(' Brunch ');
      expect(await n.submit(), 'g1');
      verify(() => repo.create(['sarah', 'tom'], name: 'Brunch')).called(1);
    });

    test('compte suspendu → erreur conservée dans l\'état', () async {
      when(() => repo.create(any(), name: any(named: 'name'))).thenThrow(const SuspendedFailure());
      final c = container();
      c.listen(newConversationProvider, (_, _) {});
      final n = c.read(newConversationProvider.notifier)..toggle('lea');
      expect(await n.submit(), isNull);
      expect(c.read(newConversationProvider).submit.error, isA<SuspendedFailure>());
    });

    test('candidats : ni moi ni les comptes suspendus, filtrés par la recherche', () async {
      final c = ProviderContainer(overrides: [
        conversationRepositoryProvider.overrideWithValue(repo),
        currentUidProvider.overrideWithValue('me'),
        allUsersProvider.overrideWith((ref) => Stream.value([
          ...users.values,
          const AppUser(uid: 'spam', displayName: 'Spam', handle: 'spam', status: UserStatus.suspended),
        ])),
      ]);
      addTearDown(c.dispose);
      c.listen(newConversationCandidatesProvider, (_, _) {});
      await c.read(allUsersProvider.future);
      expect(c.read(newConversationCandidatesProvider).value!.map((u) => u.uid),
          ['lea', 'yanis', 'sarah', 'tom', 'nina']);
      c.read(newConversationProvider.notifier).setQuery('lea');
      expect(c.read(newConversationCandidatesProvider).value!.map((u) => u.uid), ['lea']);
    });
  });
}
