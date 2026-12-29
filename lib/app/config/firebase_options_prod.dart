// Firebase de produção (projeto runner085-prod), só para `main_prod.dart`.
// As chaves abaixo identificam o app e não são segredo: o que protege os
// dados são o login e as regras do Firestore.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

/// [FirebaseOptions] de produção, para Android e iOS.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAk7OAgK192anebSYv2sNmQfoPgTvKgB0w',
    appId: '1:396546302447:android:e802c441592822c874961a',
    messagingSenderId: '396546302447',
    projectId: 'runner085-prod',
    storageBucket: 'runner085-prod.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDo4INgKihP3zP5kBWZ4d9MpnzEiYz7kjI',
    appId: '1:396546302447:ios:df44e88793d9f2cc74961a',
    messagingSenderId: '396546302447',
    projectId: 'runner085-prod',
    storageBucket: 'runner085-prod.firebasestorage.app',
    iosBundleId: 'com.runner085.runner085',
  );
}
