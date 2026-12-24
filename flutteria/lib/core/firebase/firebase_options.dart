// Configuration Firebase du projet `spotshare-dc95e`.
//
// Valeurs de la console Firebase. Ces clés client sont publiques par nature :
// la sécurité vient de Firebase Auth et des règles Firestore.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  /// Options de la plateforme courante (web, Android ou iOS).
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => ios,
      // Android, et par défaut le bureau (Windows/Linux) pour les essais.
      _ => android,
    };
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBdpnItNOLx583dOFokXH6xXt6mZscezCQ',
    appId: '1:433515601319:android:aa37b9ab04dd68122b6a82',
    messagingSenderId: '433515601319',
    projectId: 'spotshare-dc95e',
    storageBucket: 'spotshare-dc95e.firebasestorage.app',
  );

  // Web : reprend la clé et l'appId Android (pas d'app web déclarée) ;
  // authDomain est obligatoire pour Firebase Auth sur le web.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBdpnItNOLx583dOFokXH6xXt6mZscezCQ',
    appId: '1:433515601319:android:aa37b9ab04dd68122b6a82',
    messagingSenderId: '433515601319',
    projectId: 'spotshare-dc95e',
    authDomain: 'spotshare-dc95e.firebaseapp.com',
    storageBucket: 'spotshare-dc95e.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA6aT2MIB7VuSVj8dvmWkIMuykuXv8SzPA',
    appId: '1:433515601319:ios:c188f237c52e78792b6a82',
    messagingSenderId: '433515601319',
    projectId: 'spotshare-dc95e',
    storageBucket: 'spotshare-dc95e.firebasestorage.app',
    iosClientId:
        '433515601319-ojfth28bfusdd17bcrn67rvdiqg2nfmg.apps.googleusercontent.com',
    iosBundleId: 'fr.hainu.spotshare',
  );
}
