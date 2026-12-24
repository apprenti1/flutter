import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/api/api_client.dart';
import 'package:flutteria/core/errors/failure.dart';
import 'package:flutteria/data/datasources/collections.dart';
import 'package:flutteria/data/repositories/conversation_repository_impl.dart';
import 'package:flutteria/domain/entities/entities.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Repository de la messagerie : lectures sur un faux Firestore, écritures
/// vérifiées sur un faux client HTTP (MSG-01 à MSG-11).
void main() {
  late FakeFirebaseFirestore db;
  late List<http.Request> requests;
  late int status;
  late Object? responseBody;

  ConversationRepositoryImpl repo() => ConversationRepositoryImpl(
    Collections(db),
    ApiClient(
      baseUrl: 'https://api.test',
      tokenProvider: () async => 'tok',
      httpClient: MockClient((request) async {
        requests.add(request);
        final text = responseBody == null ? '' : jsonEncode(responseBody);
        return http.Response.bytes(utf8.encode(text), status);
      }),
    ),
  );

  setUp(() async {
    db = FakeFirebaseFirestore();
    requests = [];
    status = 201;
    responseBody = {'id': 'new'};
    await db.collection('conversations').doc('m1').set({
      'participants': ['lea', 'me'],
      'isGroup': false,
      'name': null,
      'lastReadAt': {'me': Timestamp.fromDate(DateTime.utc(2026, 12, 10, 9))},
      'lastMessage': {
        'preview': 'Carrément',
        'from': 'lea',
        'createdAt': Timestamp.fromDate(DateTime.utc(2026, 12, 10, 9, 10)),
      },
    });
    for (var i = 0; i < 35; i++) {
      await db.collection('conversations').doc('m1').collection('messages').doc('x$i').set({
        'from': i.isEven ? 'lea' : 'me',
        'text': 'message $i',
        'createdAt': Timestamp.fromDate(DateTime.utc(2026, 12, 10, 8, i)),
      });
    }
  });

  test('watchConversation lit le document et null s\'il n\'existe pas', () async {
    final c = await repo().watchConversation('m1').first;
    expect(c!.participants, ['lea', 'me']);
    expect(c.isUnreadFor('me'), isTrue);
    expect(await repo().watchConversation('absent').first, isNull);
  });

  test('watchMessages : 30 messages par page, du plus récent au plus ancien (MSG-11)', () async {
    final page = await repo().watchMessages('m1').first;
    expect(page, hasLength(30));
    expect(page.first.id, 'x34');
    expect(page.last.id, 'x5');
    final more = await repo().watchMessages('m1', limit: 60).first;
    expect(more, hasLength(35));
  });

  test('create : 1 personne → POST /conversations sans nom, renvoie l\'id dm_', () async {
    status = 200;
    responseBody = {'id': 'dm_lea_me'};
    expect(await repo().create(['lea']), 'dm_lea_me');
    expect(requests.single.url.path, '/conversations');
    expect(jsonDecode(requests.single.body), {'participantIds': ['lea']});
  });

  test('create : groupe avec nom trimé (MSG-02)', () async {
    await repo().create(['sarah', 'tom'], name: '  Brunch  ');
    expect(jsonDecode(requests.single.body), {
      'participantIds': ['sarah', 'tom'],
      'name': 'Brunch',
    });
  });

  test('send : texte, spot ou post (MSG-03)', () async {
    await repo().send('m1', const MessageDraft.text('Salut'));
    await repo().send('m1', const MessageDraft.spot('s1'));
    await repo().send('m1', const MessageDraft.post('p3'));
    expect(requests.map((r) => r.url.path).toSet(), {'/conversations/m1/messages'});
    expect(requests.map((r) => jsonDecode(r.body)).toList(), [
      {'text': 'Salut'},
      {'spotId': 's1'},
      {'postId': 'p3'},
    ]);
  });

  test('markRead et leave : POST sur les bons chemins (204)', () async {
    status = 204;
    responseBody = null;
    await repo().markRead('m1');
    await repo().leave('g1');
    expect(requests.map((r) => '${r.method} ${r.url.path}').toList(), [
      'POST /conversations/m1/read',
      'POST /conversations/g1/leave',
    ]);
  });

  test('compte suspendu → SuspendedFailure ; pas participant → ForbiddenFailure', () async {
    status = 403;
    responseBody = {'detail': 'Compte suspendu', 'code': 'suspended'};
    await expectLater(repo().send('m1', const MessageDraft.text('x')), throwsA(isA<SuspendedFailure>()));
    responseBody = {'detail': 'Non', 'code': 'not_participant'};
    await expectLater(
      repo().markRead('m9'),
      throwsA(isA<ForbiddenFailure>().having((f) => f.code, 'code', 'not_participant')),
    );
  });
}
