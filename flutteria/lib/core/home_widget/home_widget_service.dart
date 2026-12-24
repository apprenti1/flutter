import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import 'home_widget_data.dart';

/// Lit et écrit les données du widget Android, puis lui demande de se redessiner.
///
/// Utilisable dans l'app ET dans l'isolat d'arrière-plan des push (aucun
/// provider ici) : `HomeWidgetService().recordPush(message.data)`.
class HomeWidgetService {
  const HomeWidgetService();

  /// Nom complet de la classe Kotlin du widget.
  static const androidProvider = 'fr.hainu.flutteria.SpotShareWidgetProvider';

  /// Widget d'écran d'accueil : Android seulement (iOS : voir docs/PUSH_WIDGETS.md).
  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<HomeWidgetData> read() async {
    final values = <String, Object?>{};
    for (final key in const [
      HomeWidgetKeys.unreadMessages,
      HomeWidgetKeys.unreadNotifications,
      HomeWidgetKeys.lastText,
      HomeWidgetKeys.countedConversations,
    ]) {
      values[key] = await HomeWidget.getWidgetData<Object>(key);
    }
    return HomeWidgetData.fromStorage((key) => values[key]);
  }

  Future<void> write(HomeWidgetData data) async {
    for (final entry in data.toStorage().entries) {
      await HomeWidget.saveWidgetData<Object>(entry.key, entry.value);
    }
    await HomeWidget.updateWidget(qualifiedAndroidName: androidProvider);
  }

  /// Push reçu : dernier texte + compteurs approximatifs. Ne lève jamais.
  Future<void> recordPush(Map<String, dynamic> data) async {
    if (!supported) return;
    try {
      await write((await read()).withPush(data));
    } catch (error) {
      debugPrint('widget : mise à jour impossible ($error)');
    }
  }

  /// Valeurs exactes (app ouverte). Ne lève jamais.
  Future<void> updateCounts({required int messages, required int notifications}) async {
    if (!supported) return;
    try {
      await write((await read()).withExactCounts(messages: messages, notifications: notifications));
    } catch (error) {
      debugPrint('widget : mise à jour impossible ($error)');
    }
  }

  /// Déconnexion : le widget revient à vide.
  Future<void> clear() async {
    if (!supported) return;
    try {
      await write(const HomeWidgetData());
    } catch (_) {}
  }

  /// Boutons du widget touchés (lancement de l'app compris) → routes à ouvrir.
  Stream<String> launches() =>
      supported ? HomeWidget.launches<String>(widgetUriToRoute) : const Stream.empty();
}
