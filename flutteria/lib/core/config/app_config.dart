/// Configuration choisie à la compilation avec `--dart-define`.
///
/// Exemple en local (émulateurs Firebase + API de dev) :
/// `flutter run --dart-define=USE_EMULATORS=true --dart-define=API_URL=http://127.0.0.1:8000`
class AppConfig {
  const AppConfig._();

  /// URL de base de l'API FastAPI (sans `/` final).
  static const String apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://hainu.fr/spotshare/api',
  );

  /// `true` : Auth et Firestore pointent vers les émulateurs locaux.
  static const bool useEmulators = bool.fromEnvironment('USE_EMULATORS');

  /// Hôte des émulateurs (127.0.0.1 sur le web et iOS ; 10.0.2.2 sur l'émulateur Android).
  static const String emulatorHost = String.fromEnvironment(
    'EMULATOR_HOST',
    defaultValue: '127.0.0.1',
  );

  /// Délai maximal d'une requête HTTP (API-05).
  static const Duration httpTimeout = Duration(seconds: 15);

  /// Domaine des liens partagés (décision 4).
  static const String shareBaseUrl = 'https://hainu.fr/spotshare';
}
