import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'background/background_sync.dart';
import 'home_widget/home_widget_providers.dart';
import 'notifications/push_providers.dart';
import 'notifications/push_service.dart';
import 'offline/offline_providers.dart';
import 'router/app_router.dart';

/// Branche l'app sur le système du téléphone, une seule fois (lu dans `app.dart`) :
/// 1. push FCM : écoute, jeton enregistré à la connexion, retiré à la déconnexion ;
/// 2. widget d'écran d'accueil : compteurs mis à jour, boutons → pages ;
/// 3. tâches de fond : file hors ligne vidée même app fermée.
/// Ne fait rien sur le web, le bureau et dans les tests (pas de Firebase).
final systemIntegrationProvider = Provider<void>((ref) {
  if (!PushService.supported || !_firebaseReady()) return;
  final router = ref.watch(routerProvider);

  // Chemin courant → conversation ouverte (pas de bannière pour elle).
  void onNavigate() => scheduleMicrotask(
    () => ref.read(currentPathProvider.notifier).set(router.routerDelegate.currentConfiguration.uri.path),
  );
  router.routerDelegate.addListener(onNavigate);
  ref.onDispose(() => router.routerDelegate.removeListener(onNavigate));

  _wirePush(ref);
  _wireHomeWidget(ref);
  _wireBackgroundSync(ref);
});

bool _firebaseReady() {
  try {
    return Firebase.apps.isNotEmpty;
  } catch (_) {
    return false;
  }
}

void _wirePush(Ref ref) {
  final push = ref.read(pushServiceProvider);
  unawaited(push.start());
  // Connexion → enregistrer le jeton ; déconnexion → l'oublier.
  ref.listen<String?>(currentUidProvider, (previous, uid) {
    if (uid != null && ref.read(pushEnabledProvider)) unawaited(push.register());
    if (uid == null && previous != null) {
      unawaited(push.unregister(signedIn: false));
      unawaited(ref.read(homeWidgetServiceProvider).clear());
    }
  }, fireImmediately: true);
  // Réglage « Notifications push » (Paramètres).
  ref.listen<bool>(pushEnabledProvider, (_, enabled) {
    if (ref.read(currentUidProvider) == null) return;
    unawaited(enabled ? push.register() : push.unregister(signedIn: true));
    ref.invalidate(pushBlockedProvider);
  });
}

void _wireHomeWidget(Ref ref) {
  final widget = ref.read(homeWidgetServiceProvider);
  void update() {
    if (ref.read(currentUidProvider) == null) return;
    final notifications = ref.read(unreadNotificationsCountProvider).value;
    if (notifications == null) return; // pas encore chargé
    unawaited(
      widget.updateCounts(messages: ref.read(unreadConversationsCountProvider), notifications: notifications),
    );
  }

  ref.listen(unreadNotificationsCountProvider, (_, _) => update());
  ref.listen(unreadConversationsCountProvider, (_, _) => update());
  // Boutons du widget (y compris celui qui a lancé l'app).
  final router = ref.read(routerProvider);
  final sub = widget.launches().listen((route) => openPushRoute(router, route), onError: (_) {});
  ref.onDispose(sub.cancel);
}

void _wireBackgroundSync(Ref ref) {
  unawaited(BackgroundSync.init().catchError((Object e) {}));
  // Un envoi attend le réseau : Android le fera dès son retour, app fermée ou non.
  ref.listen(pendingOpsProvider, (_, ops) {
    final waiting = ops.value?.any((op) => !op.isFailed) ?? false;
    if (waiting && !ref.read(isOnlineProvider)) unawaited(BackgroundSync.scheduleWhenOnline());
  });
}
