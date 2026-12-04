import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'Firebase está configurado únicamente para Android en este proyecto.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBIi2CRbjx3XLVmPE9pEcPDbKBuSO7IxLM',
    appId: '1:520895921389:android:2f231ac31a6e112d58a0e4',
    messagingSenderId: '520895921389',
    projectId: 'medilink-ac3e7',
  );
}
