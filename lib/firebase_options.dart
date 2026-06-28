import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Replace this file by running `flutterfire configure` for your Firebase project.
/// The values below are placeholders so the source code stays complete.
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
          'Firebase options are not configured for Linux.',
        );
      default:
        throw UnsupportedError('Unsupported platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDdnUEutWZHsKgtEUFqUdtu69h1SacaOzA',
    appId: '1:352338313801:web:4713ce2e67f026c55d3598',
    messagingSenderId: '352338313801',
    projectId: 'mytaskmanager-200b0',
    authDomain: 'mytaskmanager-200b0.firebaseapp.com',
    storageBucket: 'mytaskmanager-200b0.firebasestorage.app',
    measurementId: 'G-SGTCS032L0',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC_A9EEF9Cmuz89bz1SaMiALCWmBq7fENI',
    appId: '1:352338313801:android:efdc7310d6fc0a565d3598',
    messagingSenderId: '352338313801',
    projectId: 'mytaskmanager-200b0',
    storageBucket: 'mytaskmanager-200b0.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBsVjTEewZ1cxHygB3M6oyODsJCsuO8lKU',
    appId: '1:352338313801:ios:010d118a9d2942b95d3598',
    messagingSenderId: '352338313801',
    projectId: 'mytaskmanager-200b0',
    storageBucket: 'mytaskmanager-200b0.firebasestorage.app',
    iosBundleId: 'com.example.mytaskmanager',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBsVjTEewZ1cxHygB3M6oyODsJCsuO8lKU',
    appId: '1:352338313801:ios:010d118a9d2942b95d3598',
    messagingSenderId: '352338313801',
    projectId: 'mytaskmanager-200b0',
    storageBucket: 'mytaskmanager-200b0.firebasestorage.app',
    iosBundleId: 'com.example.mytaskmanager',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDdnUEutWZHsKgtEUFqUdtu69h1SacaOzA',
    appId: '1:352338313801:web:c43cbaabaa9446955d3598',
    messagingSenderId: '352338313801',
    projectId: 'mytaskmanager-200b0',
    authDomain: 'mytaskmanager-200b0.firebaseapp.com',
    storageBucket: 'mytaskmanager-200b0.firebasestorage.app',
    measurementId: 'G-3J8F75M667',
  );
}
