import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'home_widget_service.dart';

/// Service du widget d'écran d'accueil (remplaçable dans les tests).
final homeWidgetServiceProvider = Provider<HomeWidgetService>((ref) => const HomeWidgetService());
