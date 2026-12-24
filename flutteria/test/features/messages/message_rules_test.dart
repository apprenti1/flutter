import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:flutteria/features/messages/domain/message_rules.dart';
import 'package:flutteria/features/messages/presentation/widgets/message_format.dart';
import 'package:flutteria/l10n/gen/app_localizations_fr.dart';

import 'msg_fixtures.dart';

void main() {
  group('non lus (MSG-07, vecteurs §5.4.5)', () {
    test('messages non lus par conversation', () {
      expect(unreadMessageCount(m1, m1Messages, 'me'), 1);
      expect(unreadMessageCount(m2, m2Messages, 'me'), 2);
      expect(unreadMessageCount(m3, m3Messages, 'me'), 1);
      expect(unreadMessageCount(m4, m4Messages, 'me'), 0);
    });

    test('pastille = 3 conversations non lues (4 messages)', () {
      final convs = [m1, m2, m3, m4];
      expect(convs.where((c) => c.isUnreadFor('me')).length, 3);
      final total = unreadMessageCount(m1, m1Messages, 'me') +
          unreadMessageCount(m2, m2Messages, 'me') +
          unreadMessageCount(m3, m3Messages, 'me') +
          unreadMessageCount(m4, m4Messages, 'me');
      expect(total, 4);
    });

    test('lastReadAt absent = tout est non lu', () {
      final c = Conversation(id: 'c', participants: const ['me', 'lea']);
      expect(unreadMessageCount(c, m1Messages, 'me'), 3);
    });
  });

  group('« Vu » (MSG-08)', () {
    test('m1 : lea a lu après x3 → Vu', () {
      final mine = myLastMessage(m1Messages, 'me')!;
      expect(mine.id, 'x3');
      expect(seenStatus(m1, mine, 'me'), isA<SeenByOther>());
    });

    test('m2 : yanis a lu après x5 → Vu', () {
      expect(seenStatus(m2, myLastMessage(m2Messages, 'me')!, 'me'), isA<SeenByOther>());
    });

    test('m3 : aucun message de moi', () {
      expect(myLastMessage(m3Messages, 'me'), isNull);
    });

    test('m4 : borne incluse (lu à 12:00, envoyé à 12:00) → Vu', () {
      expect(seenStatus(m4, myLastMessage(m4Messages, 'me')!, 'me'), isA<SeenByOther>());
    });

    test('pas encore lu → Envoyé', () {
      final c = m4.copyWith(lastReadAt: {'nina': utc('2026-12-01T11:59:59Z')});
      expect(seenStatus(c, myLastMessage(m4Messages, 'me')!, 'me'), isA<SeenNobody>());
    });

    test('groupe : « Vu par n » compte les lecteurs', () {
      final mine = msg('y', 'me', '2026-12-10T12:00:00Z', text: 'On se retrouve là-bas ?');
      final c = m3.copyWith(lastReadAt: {
        'me': utc('2026-12-10T12:00:00Z'),
        'sarah': utc('2026-12-10T12:01:00Z'),
        'tom': utc('2026-12-10T12:00:00Z'),
      });
      expect((seenStatus(c, mine, 'me') as SeenByMany).count, 2);
    });
  });

  group('titres, recherche, aperçu', () {
    test('titre : nom du groupe, sinon l\'autre personne', () {
      expect(conversationTitle(m3, users, 'me'), 'Brunch du dimanche 🥐');
      expect(conversationTitle(m1, users, 'me'), 'Léa Martin');
      final unnamed = Conversation(id: 'g', participants: const ['me', 'sarah', 'tom'], isGroup: true);
      expect(conversationTitle(unnamed, users, 'me'), 'Sarah, Tom');
    });

    test('recherche par nom de groupe, nom ou pseudo, sans accents (MSG-06)', () {
      expect(conversationMatches(m1, 'lea', users, 'me'), isTrue);
      expect(conversationMatches(m3, 'brunch', users, 'me'), isTrue);
      expect(conversationMatches(m3, 'tom.le', users, 'me'), isTrue);
      expect(conversationMatches(m2, 'nina', users, 'me'), isFalse);
      expect(conversationMatches(m2, '  ', users, 'me'), isTrue);
    });

    test('aperçu : Vous, prénom de l\'expéditeur du groupe, partage traduit', () {
      final l10n = AppLocalizationsFr();
      expect(conversationPreview(l10n, m4, users, 'me'), 'Vous : Avec plaisir 😊');
      expect(conversationPreview(l10n, m3, users, 'me'), "Sarah : J'ai réservé pour 4 à 11h30");
      expect(conversationPreview(l10n, m1, users, 'me'), 'Carrément, 18h là-bas 🌅');
      final shared = m1.copyWith(
        lastMessage: LastMessage(preview: 'Post partagé', from: 'lea', createdAt: utc('2026-12-10T10:00:00Z')),
      );
      expect(conversationPreview(l10n, shared, users, 'me'), 'a partagé un post');
      final empty = Conversation(id: 'e', participants: const ['me', 'lea']);
      expect(conversationPreview(l10n, empty, users, 'me'), 'Démarrez la conversation');
    });

    test('heure courte : horloge le jour même, sinon durée', () {
      final l10n = AppLocalizationsFr();
      final now = DateTime(2026, 12, 10, 12);
      expect(shortTime(l10n, DateTime(2026, 12, 10, 9, 5), now: now), '09:05');
      expect(shortTime(l10n, DateTime(2026, 12, 7, 12), now: now), '3 j');
    });
  });

  group('regroupement et emoji', () {
    test('une série commence au changement d\'auteur ou après 30 min', () {
      expect(startsRun(m1Messages[1], m1Messages[0]), isFalse);
      expect(startsRun(m1Messages[2], m1Messages[1]), isTrue);
      expect(startsRun(m1Messages[0], null), isTrue);
      expect(startsNewTimeBlock(m2Messages[2], m2Messages[1]), isTrue);
    });

    test('message fait seulement d\'emoji', () {
      expect(isEmojiOnly('❤️'), isTrue);
      expect(isEmojiOnly('🔥🔥'), isTrue);
      expect(isEmojiOnly('Avec plaisir 😊'), isFalse);
      expect(isEmojiOnly('?'), isFalse);
    });
  });

  group('nouvelle conversation (MSG-01, MSG-02)', () {
    test('validation', () {
      expect(validateNewConversation({}, ''), NewConversationError.noneSelected);
      expect(validateNewConversation({'lea'}, ''), isNull);
      expect(validateNewConversation({'lea', 'tom'}, '  '), NewConversationError.nameRequired);
      expect(validateNewConversation({'lea', 'tom'}, 'Brunch'), isNull);
      expect(validateNewConversation({'lea', 'tom'}, 'x' * 51), NewConversationError.nameTooLong);
      final twenty = {for (var i = 0; i < 20; i++) 'u$i'};
      expect(validateNewConversation(twenty, 'Groupe'), NewConversationError.tooMany);
      expect(validateNewConversation(twenty.skip(1).toSet(), 'Groupe'), isNull);
    });
  });
}
