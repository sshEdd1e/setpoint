import 'package:firebase_core/firebase_core.dart';

/// Liga o modo Firebase: `--dart-define=USE_FIREBASE=true`.
const bool kUseFirebase = bool.fromEnvironment('USE_FIREBASE');

/// As chaves do projeto Firebase NÃO ficam no código. Elas são passadas na
/// execução/compilação com `--dart-define-from-file=firebase.env.json`
/// (arquivo ignorado pelo Git; veja `firebase.env.example.json`).
FirebaseOptions firebaseOptionsFromEnvironment() {
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  const storageBucket = String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

  if (apiKey.isEmpty || appId.isEmpty || projectId.isEmpty) {
    throw StateError(
      'USE_FIREBASE=true, mas as chaves do Firebase não foram informadas. '
      'Rode com --dart-define-from-file=firebase.env.json.',
    );
  }

  return FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: senderId,
    projectId: projectId,
    authDomain: authDomain.isEmpty ? null : authDomain,
    storageBucket: storageBucket.isEmpty ? null : storageBucket,
  );
}
