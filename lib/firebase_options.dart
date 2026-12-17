// GENERATED FILE - DO NOT MODIFY BY HAND
// Run: flutterfire configure --project=dawa-link
// to regenerate this file.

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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
              'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Android: values taken from google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCitKdfKpHnjA9_QHt81VxN39xhbvH4ZB8',
    appId: '1:1842874949:android:a9e74d6fe5af11d96b712c',
    messagingSenderId: '1842874949',
    projectId: 'dawa-link',
    storageBucket: 'dawa-link.firebasestorage.app',
  );

  // ⚠️ iOS / web / macOS / windows still need real appIds.
  // Run `flutterfire configure --project=dawa-link` to generate them.
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCitKdfKpHnjA9_QHt81VxN39xhbvH4ZB8',
    appId: 'YOUR_APP_ID',
    messagingSenderId: '1842874949',
    projectId: 'dawa-link',
    storageBucket: 'dawa-link.appspot.com',
    iosBundleId: 'com.example.untitled',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCitKdfKpHnjA9_QHt81VxN39xhbvH4ZB8',
    appId: 'YOUR_APP_ID',
    messagingSenderId: '1842874949',
    projectId: 'dawa-link',
    authDomain: 'dawa-link.firebaseapp.com',
    storageBucket: 'dawa-link.appspot.com',
    measurementId: 'G-XXXXXXXXXX',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCitKdfKpHnjA9_QHt81VxN39xhbvH4ZB8',
    appId: 'YOUR_APP_ID',
    messagingSenderId: '1842874949',
    projectId: 'dawa-link',
    storageBucket: 'dawa-link.appspot.com',
    iosBundleId: 'com.example.untitled',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCitKdfKpHnjA9_QHt81VxN39xhbvH4ZB8',
    appId: 'YOUR_APP_ID',
    messagingSenderId: '1842874949',
    projectId: 'dawa-link',
    authDomain: 'dawa-link.firebaseapp.com',
    storageBucket: 'dawa-link.appspot.com',
    measurementId: 'G-XXXXXXXXXX',
  );
}