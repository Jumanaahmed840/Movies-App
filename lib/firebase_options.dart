import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAT3nIaK2_NWMj7-a4LuEw_f57f3L2hqnE',
    appId: '1:559781617843:web:e63d0e51c20138111410c6',
    messagingSenderId: '559781617843',
    projectId: 'movies-app-b315d',
    authDomain: 'movies-app-b315d.firebaseapp.com',
    storageBucket: 'movies-app-b315d.firebasestorage.app',
    measurementId: 'G-4C44Y6RV6L',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAJzENIQ0KWioOf1wXI50ikLXm_okhjtck',
    appId: '1:559781617843:android:5fc885184aab6f171410c6',
    messagingSenderId: '559781617843',
    projectId: 'movies-app-b315d',
    storageBucket: 'movies-app-b315d.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCsDk2ZvVV3chbQg4a_6TZb1Sizb6la_14',
    appId: '1:559781617843:ios:a6336fdf965f3bd41410c6',
    messagingSenderId: '559781617843',
    projectId: 'movies-app-b315d',
    storageBucket: 'movies-app-b315d.firebasestorage.app',
    iosClientId: '559781617843-2j0g1i45mrm8u8o2v1lmprj2r6dlf4r5.apps.googleusercontent.com',
    iosBundleId: 'com.example.movieApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCsDk2ZvVV3chbQg4a_6TZb1Sizb6la_14',
    appId: '1:559781617843:ios:a6336fdf965f3bd41410c6',
    messagingSenderId: '559781617843',
    projectId: 'movies-app-b315d',
    storageBucket: 'movies-app-b315d.firebasestorage.app',
    iosClientId: '559781617843-2j0g1i45mrm8u8o2v1lmprj2r6dlf4r5.apps.googleusercontent.com',
    iosBundleId: 'com.example.movieApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAT3nIaK2_NWMj7-a4LuEw_f57f3L2hqnE',
    appId: '1:559781617843:web:808c3862167679301410c6',
    messagingSenderId: '559781617843',
    projectId: 'movies-app-b315d',
    authDomain: 'movies-app-b315d.firebaseapp.com',
    storageBucket: 'movies-app-b315d.firebasestorage.app',
    measurementId: 'G-1NSERSCS78',
  );
}
