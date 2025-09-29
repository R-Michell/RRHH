// File: lib/config/firebase_options.dart

// GENERATED FILE - DO NOT EDIT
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
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyCKGY__sG_XTifcf3iUb0ACzmoAUW4wPdA",
    authDomain: "rrhh-b67b8.firebaseapp.com",
    projectId: "rrhh-b67b8",
    storageBucket: "rrhh-b67b8.firebasestorage.app",
    messagingSenderId: "674007427486",
    appId: "1:674007427486:web:00d913b0b259397458ce8f",
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: "AIzaSyCKGY__sG_XTifcf3iUb0ACzmoAUW4wPdA",
    projectId: "rrhh-b67b8",
    storageBucket: "rrhh-b67b8.firebasestorage.app",
    messagingSenderId: "674007427486",
    appId: "1:674007427486:web:00d913b0b259397458ce8f",
  );

  static const FirebaseOptions macos = web; // si no config, usa web
  static const FirebaseOptions linux = web;
  static const FirebaseOptions ios = web; // si no config, usa web
  static const FirebaseOptions android = web; // si no config, usa web
}
