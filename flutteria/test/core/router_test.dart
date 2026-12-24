import 'package:flutter_test/flutter_test.dart';
import 'package:flutteria/core/router/routes.dart';

void main() {
  String? r(String location, {bool loading = false, bool loggedIn = true, bool? mod = false}) =>
      redirectFor(Uri.parse(location), authLoading: loading, loggedIn: loggedIn, isModerator: mod);

  group('redirections (AUTH-18 à AUTH-21, BO-01)', () {
    test('chargement : on ne bouge pas', () {
      expect(r('/map', loading: true, loggedIn: false), isNull);
    });
    test('déconnecté → /login avec la page demandée', () {
      expect(r('/', loggedIn: false), '/login');
      expect(r('/spot/s1', loggedIn: false), '/login?from=%2Fspot%2Fs1');
      expect(r('/login', loggedIn: false), isNull);
      expect(r('/register', loggedIn: false), isNull);
    });
    test('connecté sur /login → page demandée ou accueil (SHARE-03)', () {
      expect(r('/login'), '/');
      expect(r('/login?from=%2Fspot%2Fs1'), '/spot/s1');
      expect(r('/login?from=https%3A%2F%2Fevil.com'), '/');
      expect(r('/map'), isNull);
    });
    test('back-office réservé aux modérateurs', () {
      expect(r('/admin', mod: false), '/');
      expect(r('/admin/users', mod: false), '/');
      expect(r('/admin', mod: true), isNull);
      expect(r('/admin', mod: null), isNull); // profil en chargement : on attend
    });
    test('liens web /spotshare/...', () {
      expect(r('/spotshare/spot/s1'), '/spot/s1');
    });
  });

  group('deep links (décision 4)', () {
    test('liens reconnus', () {
      expect(deepLinkToLocation(Uri.parse('https://hainu.fr/spotshare/spot/s1')), '/spot/s1');
      expect(deepLinkToLocation(Uri.parse('https://hainu.fr/spotshare/post/p3')), '/post/p3');
      expect(deepLinkToLocation(Uri.parse('https://hainu.fr/spot/s1')), '/spot/s1');
    });
    test('liens inconnus', () {
      expect(deepLinkToLocation(Uri.parse('https://hainu.fr/spotshare/app/')), isNull);
      expect(deepLinkToLocation(Uri.parse('https://hainu.fr/')), isNull);
    });
  });

  test('onglet d\'un chemin', () {
    expect(AppTab.ofLocation('/'), AppTab.home);
    expect(AppTab.ofLocation('/post/p1'), AppTab.home);
    expect(AppTab.ofLocation('/search/post/p1'), AppTab.search);
    expect(AppTab.ofLocation('/messages/m1'), AppTab.messages);
    expect(AppTab.ofLocation('/mapx'), AppTab.home);
  });
}
