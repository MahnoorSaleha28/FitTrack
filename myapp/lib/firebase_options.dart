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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyCRUeJAk8xDoDsnLBjLq49IqqEFwLkvo50',
    appId: '1:331341080317:web:75ccbb978a3c3dc81d0094',
    messagingSenderId: '331341080317',
    projectId: 'bmi-calculator-d14c5',
    authDomain: 'bmi-calculator-d14c5.firebaseapp.com',
    storageBucket: 'bmi-calculator-d14c5.firebasestorage.app',
    measurementId: 'G-JNNTFLZQYN',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBt9V74DOXWYdcWzqgURSFn1KRgoWOb4Xw',
    appId: '1:331341080317:android:a5173ac149efb0981d0094',
    messagingSenderId: '331341080317',
    projectId: 'bmi-calculator-d14c5',
    storageBucket: 'bmi-calculator-d14c5.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDAxG9h56eWqdIwbIlcbizsjG8I0y_IOcM',
    appId: '1:331341080317:ios:3c2409cf0507ad8c1d0094',
    messagingSenderId: '331341080317',
    projectId: 'bmi-calculator-d14c5',
    storageBucket: 'bmi-calculator-d14c5.firebasestorage.app',
    iosBundleId: 'com.nividataapps.bmicalculator',
  );
}
