import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return android;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'demo-api-key',
    appId: '1:000000000000:web:demo',
    messagingSenderId: '000000000000',
    projectId: 'minion-pet-care-demo',
    authDomain: 'minion-pet-care-demo.firebaseapp.com',
    storageBucket: 'minion-pet-care-demo.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'demo-api-key',
    appId: '1:1028690218200:android:b1e0896854a710a9729bad',
    messagingSenderId: '000000000000',
    projectId: 'minion-pet-care-demo',
    storageBucket: 'minion-pet-care-demo.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'demo-api-key',
    appId: '1:000000000000:ios:demo',
    messagingSenderId: '000000000000',
    projectId: 'minion-pet-care-demo',
    storageBucket: 'minion-pet-care-demo.appspot.com',
    iosBundleId: 'com.example.minionPetCare',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'demo-api-key',
    appId: '1:000000000000:macos:demo',
    messagingSenderId: '000000000000',
    projectId: 'minion-pet-care-demo',
    storageBucket: 'minion-pet-care-demo.appspot.com',
    iosBundleId: 'com.example.minionPetCare',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'demo-api-key',
    appId: '1:1028690218200:web:292b2283cc457b87729bad',
    messagingSenderId: '000000000000',
    projectId: 'minion-pet-care-demo',
    authDomain: 'minion-pet-care-demo.firebaseapp.com',
    storageBucket: 'minion-pet-care-demo.appspot.com',
  );
}
