import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import 'firebase_options.dart';

/// Initialise Firebase avant `runApp`.
///
/// Avec `--dart-define=USE_EMULATORS=true`, Auth et Firestore parlent aux
/// émulateurs locaux : on ne touche jamais la vraie base pendant le dev.
Future<void> initFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Cache hors ligne de Firestore (OFF-01), réglé AVANT tout appel Firestore.
  // Sur le web on garde le cache mémoire par défaut.
  if (!kIsWeb) {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  if (AppConfig.useEmulators) {
    // Sur l'émulateur Android, 127.0.0.1 est converti en 10.0.2.2 par FlutterFire.
    await FirebaseAuth.instance.useAuthEmulator(AppConfig.emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(AppConfig.emulatorHost, 8080);
  }
}
