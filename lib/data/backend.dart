import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase/firebase_backend.dart';
import 'firebase/firebase_config.dart';
import 'local/local_backend.dart';
import 'repositories.dart';

/// Agrupa os repositórios usados pelo app e escolhe a implementação:
/// * padrão: `LocalBackend` (demonstração, dados no navegador);
/// * `--dart-define=USE_FIREBASE=true`: `FirebaseBackend`.
class Backend {
  const Backend({
    required this.courts,
    required this.bookings,
    required this.auth,
    required this.isDemo,
  });

  final CourtRepository courts;
  final BookingRepository bookings;
  final AuthRepository auth;

  /// `true` quando os dados são locais (modo demonstração).
  final bool isDemo;

  static Future<Backend> create() async {
    if (kUseFirebase) {
      await Firebase.initializeApp(options: firebaseOptionsFromEnvironment());
      final fb = FirebaseBackend(FirebaseFirestore.instance, FirebaseAuth.instance);
      return Backend(courts: fb, bookings: fb, auth: fb, isDemo: false);
    }
    final local = LocalBackend(await SharedPreferences.getInstance());
    await local.ensureSeeded();
    return Backend(courts: local, bookings: local, auth: local, isDemo: true);
  }
}
