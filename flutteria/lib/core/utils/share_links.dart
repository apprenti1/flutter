import '../config/app_config.dart';

/// Liens partagés (décision 4) : ouverts par l'app grâce aux App Links.
String spotShareUrl(String spotId) => '${AppConfig.shareBaseUrl}/spot/$spotId';
String postShareUrl(String postId) => '${AppConfig.shareBaseUrl}/post/$postId';
