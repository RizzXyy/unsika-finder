import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyARTJmBwat26tfCA9SfLpGovB14PILQuYo',
    appId: '1:810276202121:web:7638dd478896cfd3974858',
    messagingSenderId: '810276202121',
    projectId: 'unsika-finder-62219',
    authDomain: 'unsika-finder-62219.firebaseapp.com',
    storageBucket: 'unsika-finder-62219.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyARTJmBwat26tfCA9SfLpGovB14PILQuYo',
    appId: '1:810276202121:android:b89fd5d5d7ea08e9429a54',
    messagingSenderId: '810276202121',
    projectId: 'unsika-finder-62219',
    storageBucket: 'unsika-finder-62219.firebasestorage.app',
  );
}