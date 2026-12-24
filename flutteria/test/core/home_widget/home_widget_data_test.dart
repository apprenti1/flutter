import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/home_widget/home_widget_data.dart';

void main() {
  group('HomeWidgetData', () {
    test('un message compte sa conversation une seule fois', () {
      const empty = HomeWidgetData();
      final once = empty.withPush({'type': 'message', 'conversationId': 'c1', 'title': 'Léa', 'body': 'Salut'});
      final twice = once.withPush({'type': 'message', 'conversationId': 'c1', 'title': 'Léa', 'body': 'Ça va ?'});
      final other = twice.withPush({'type': 'message', 'conversationId': 'c2', 'title': 'Apéro', 'body': 'Tom : go'});
      expect(once.unreadMessages, 1);
      expect(twice.unreadMessages, 1);
      expect(twice.lastText, 'Léa : Ça va ?');
      expect(other.unreadMessages, 2);
    });

    test('une notification incrémente le compteur et devient le dernier texte', () {
      final data = const HomeWidgetData(unreadNotifications: 2).withPush({
        'type': 'like',
        'title': 'SpotShare',
        'body': 'Léa a aimé votre post.',
      });
      expect(data.unreadNotifications, 3);
      expect(data.lastText, 'Léa a aimé votre post.');
    });

    test('les valeurs exactes remplacent les approximations ; tout lu efface le texte', () {
      final approx = const HomeWidgetData().withPush({'type': 'message', 'conversationId': 'c1', 'body': 'x'});
      final exact = approx.withExactCounts(messages: 3, notifications: 1);
      expect(exact.unreadMessages, 3);
      expect(exact.countedConversations, isEmpty);
      expect(exact.lastText, 'x');
      expect(exact.withExactCounts(messages: 0, notifications: 0).lastText, isNull);
    });

    test('aller-retour par le stockage natif', () {
      final data = const HomeWidgetData(
        unreadMessages: 4,
        unreadNotifications: 7,
        lastText: 'Bonjour',
        countedConversations: {'c1', 'c2'},
      );
      final storage = data.toStorage();
      expect(storage['unreadMessages'], 4);
      expect(storage['lastText'], 'Bonjour');
      expect(HomeWidgetData.fromStorage((key) => storage[key]), data);
      // Android peut rendre des Long ; une valeur absente vaut 0 / null
      expect(HomeWidgetData.fromStorage((key) => null), const HomeWidgetData());
    });
  });

  test('widgetUriToRoute', () {
    expect(widgetUriToRoute(Uri.parse('spotshare://widget/create')), '/create');
    expect(widgetUriToRoute(Uri.parse('spotshare://widget/messages')), '/messages');
    expect(widgetUriToRoute(Uri.parse('spotshare://widget/notifications')), '/notifications');
    expect(widgetUriToRoute(Uri.parse('spotshare://widget/open')), '/');
    expect(widgetUriToRoute(Uri.parse('spotshare://widget')), '/');
  });
}
