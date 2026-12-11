import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// The MachiNow Firebase project ("machinow", Tokyo region).
///
/// These values identify the project; they are not secrets. What protects the
/// data is `firestore.rules` and the Auth settings in the Firebase console.
/// Android and iOS are added once their config files exist.
abstract final class MachiNowFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    throw UnsupportedError(
      'Firebase is set up for the web build only so far. '
      'Add the Android and iOS apps in the Firebase console first.',
    );
  }

  static const web = FirebaseOptions(
    apiKey: 'AIzaSyDUwMxw_bMgmMSRKo7KkP-H574nYNQ3dVU',
    appId: '1:124265546019:web:9d5c55a2f256163a688c96',
    messagingSenderId: '124265546019',
    projectId: 'machinow',
    authDomain: 'machinow.firebaseapp.com',
    storageBucket: 'machinow.firebasestorage.app',
  );
}
