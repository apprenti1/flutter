import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'routes.dart';

/// Pourquoi un onglet doit revenir à son état de base (NAV, BRIEF).
enum TabEventKind {
  /// L'utilisateur a touché l'onglet déjà actif : remonter en haut.
  reselected,

  /// L'utilisateur a quitté cet onglet : fermer, mettre les vidéos en pause.
  left,
}

/// Événement d'onglet. [serial] change à chaque fois, pour que deux taps
/// successifs sur le même onglet soient bien deux événements différents.
class TabEvent {
  const TabEvent(this.tab, this.kind, this.serial);
  final AppTab tab;
  final TabEventKind kind;
  final int serial;
}

/// Écouté par les écrans d'onglet :
/// ```dart
/// ref.listen(tabEventProvider, (_, e) {
///   if (e?.tab == AppTab.home) _scrollController.animateTo(0, ...);
/// });
/// ```
class TabEventNotifier extends Notifier<TabEvent?> {
  var _serial = 0;

  @override
  TabEvent? build() => null;

  void emit(AppTab tab, TabEventKind kind) => state = TabEvent(tab, kind, ++_serial);
}

final tabEventProvider = NotifierProvider<TabEventNotifier, TabEvent?>(TabEventNotifier.new);

/// Alias demandé par le plan : même provider.
final tabReselectProvider = tabEventProvider;

/// Onglet actif (mis à jour par l'AppShell).
class CurrentTabNotifier extends Notifier<AppTab> {
  @override
  AppTab build() => AppTab.home;

  void set(AppTab tab) {
    if (state != tab) state = tab;
  }
}

final currentTabProvider = NotifierProvider<CurrentTabNotifier, AppTab>(CurrentTabNotifier.new);
