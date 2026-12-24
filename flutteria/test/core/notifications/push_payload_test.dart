import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/notifications/push_payload.dart';

void main() {
  group('routeFromPushData', () {
    test('garde les routes connues envoyées par le serveur', () {
      expect(routeFromPushData({'route': '/post/p1'}), '/post/p1');
      expect(routeFromPushData({'route': '/spot/s-1'}), '/spot/s-1');
      expect(routeFromPushData({'route': '/user/lea'}), '/user/lea');
      expect(routeFromPushData({'route': '/messages/dm_lea_me'}), '/messages/dm_lea_me');
      expect(routeFromPushData({'route': '/admin/suggestions'}), '/admin/suggestions');
    });

    test('refuse une route inconnue et se rabat sur les ids', () {
      expect(routeFromPushData({'route': 'https://pirate.example'}), '/notifications');
      expect(routeFromPushData({'route': '/post/../admin'}), '/notifications');
      expect(routeFromPushData({'conversationId': 'c1'}), '/messages/c1');
      expect(routeFromPushData({'postId': 'p2'}), '/post/p2');
      expect(routeFromPushData({'spotId': 's3'}), '/spot/s3');
      expect(routeFromPushData({}), '/notifications');
    });
  });

  test('conversationIdOfPath', () {
    expect(conversationIdOfPath('/messages/dm_lea_me'), 'dm_lea_me');
    expect(conversationIdOfPath('/messages'), isNull);
    expect(conversationIdOfPath('/messages/c1/user/lea'), isNull);
    expect(conversationIdOfPath('/post/p1'), isNull);
  });

  group('shouldShowInForeground', () {
    const message = {'type': 'message', 'conversationId': 'c1', 'route': '/messages/c1'};

    test('pas de bannière pour la conversation ouverte', () {
      expect(shouldShowInForeground(message, openConversationId: 'c1'), isFalse);
    });

    test('bannière pour une autre conversation ou ailleurs dans l\'app', () {
      expect(shouldShowInForeground(message, openConversationId: 'c2'), isTrue);
      expect(shouldShowInForeground(message, openConversationId: null), isTrue);
    });

    test('les notifications sociales sont toujours affichées', () {
      expect(shouldShowInForeground({'type': 'like', 'route': '/post/p1'}, openConversationId: 'c1'), isTrue);
    });

    test('retrouve la conversation depuis la route si l\'id manque', () {
      expect(shouldShowInForeground({'type': 'message', 'route': '/messages/c1'}, openConversationId: 'c1'), isFalse);
    });
  });

  test('localNotificationId : une notification par conversation', () {
    final a = localNotificationId({'conversationId': 'c1', 'body': 'Salut'});
    final b = localNotificationId({'conversationId': 'c1', 'body': 'Ça va ?'});
    final c = localNotificationId({'type': 'like', 'route': '/post/p1', 'body': 'x'});
    expect(a, b);
    expect(a, isNot(c));
    expect(a, greaterThanOrEqualTo(0));
  });

  test('isMessagePush', () {
    expect(isMessagePush({'type': 'message'}), isTrue);
    expect(isMessagePush({'type': 'comment'}), isFalse);
  });
}
