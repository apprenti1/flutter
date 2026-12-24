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
    appId: '1:433515601319:android:37d406063df0d6ad2b6a82',
    messagingSenderId: '433515601319',
    projectId: 'spotshare-dc95e',
    storageBucket: 'spotshare-dc95e.firebasestorage.app',
  );

  // Web : app « Flutteria Web » ; authDomain est obligatoire pour Firebase Auth sur le web.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDK_IXyAjQLrfWSw37PcylYmVdp5Ta0g68',
    appId: '1:433515601319:web:0ad67bac299a5a702b6a82',
    messagingSenderId: '433515601319',
    projectId: 'spotshare-dc95e',
    authDomain: 'spotshare-dc95e.firebaseapp.com',
    storageBucket: 'spotshare-dc95e.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA6aT2MIB7VuSVj8dvmWkIMuykuXv8SzPA',
    appId: '1:433515601319:ios:1d28e7ec5cf817832b6a82',
    messagingSenderId: '433515601319',
    projectId: 'spotshare-dc95e',
    storageBucket: 'spotshare-dc95e.firebasestorage.app',
    iosClientId:
        '433515601319-981tvi0hg2tu6dh0gtvf6964nijd0kkd.apps.googleusercontent.com',
    iosBundleId: 'fr.hainu.flutteria',
  );

  /// Client OAuth « web » du projet : Google Sign-In le demande sur Android et iOS
  /// pour produire un jeton d'identité que Firebase Auth accepte.
  static const String googleServerClientId =
      '433515601319-61uuh7rfm5i1msvipku1q0673102thsj.apps.googleusercontent.com';
}
