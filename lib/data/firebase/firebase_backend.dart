import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/booking.dart';
import '../../models/court.dart';
import '../repositories.dart';

/// Implementação com Cloud Firestore + Firebase Authentication.
///
/// Coleções:
/// * `courts/{id}` – quadras (leitura pública, escrita só do proprietário);
/// * `bookings/{id}` – reservas (dados pessoais: leitura só do dono da
///   reserva ou do proprietário);
/// * `slots/{courtId_date_hour}` – "trava" do horário, sem dados pessoais,
///   usada para mostrar a disponibilidade e impedir reserva duplicada (R01);
/// * `dailyLimits/{telefone_data}` – contador do limite de 2 reservas/dia;
/// * `owners/{uid}` – usuários com papel de proprietário.
///
/// As regras de segurança estão em `firestore.rules` (R02).
class FirebaseBackend
    implements CourtRepository, BookingRepository, AuthRepository {
  FirebaseBackend(this._db, this._auth);

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _courts =>
      _db.collection('courts');
  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection('bookings');
  CollectionReference<Map<String, dynamic>> get _slots =>
      _db.collection('slots');
  CollectionReference<Map<String, dynamic>> get _dailyLimits =>
      _db.collection('dailyLimits');

  // ---------------------------------------------------------------- quadras

  @override
  Future<List<Court>> listCourts({bool onlyActive = false}) async {
    Query<Map<String, dynamic>> query = _courts;
    if (onlyActive) query = query.where('active', isEqualTo: true);
    final snap = await query.get();
    final courts = snap.docs.map((d) => Court.fromMap(d.id, d.data())).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return courts;
  }

  @override
  Future<Court> saveCourt(Court court) async {
    if (court.id.isEmpty) {
      final ref = _courts.doc();
      await ref.set(court.toMap());
      return court.copyWith(id: ref.id);
    }
    await _courts.doc(court.id).set(court.toMap());
    return court;
  }

  @override
  Future<void> deleteCourt(String courtId) => _courts.doc(courtId).delete();

  // --------------------------------------------------------------- reservas

  @override
  Future<Set<int>> bookedHours(String courtId, String date) async {
    final snap = await _slots
        .where('courtId', isEqualTo: courtId)
        .where('date', isEqualTo: date)
        .get();
    return snap.docs.map((d) => (d.data()['hour'] as num).toInt()).toSet();
  }

  @override
  Future<Booking> createBooking(Booking draft, {required int maxPerDay}) async {
    final uid = await clientKey();
    final bookingRef = _bookings.doc();
    final slotRef = _slots.doc(draft.slotKey);
    final limitRef = _dailyLimits.doc('${draft.clientPhone}_${draft.date}');
    final booking = Booking(
      id: bookingRef.id,
      courtId: draft.courtId,
      courtName: draft.courtName,
      date: draft.date,
      hour: draft.hour,
      clientName: draft.clientName,
      clientPhone: draft.clientPhone,
      clientKey: uid,
      price: draft.price,
      createdAt: draft.createdAt,
    );

    // A transação lê e grava atomicamente: se dois clientes confirmarem o
    // mesmo horário ao mesmo tempo, apenas um consegue (cenário alternativo 6).
    BookingException? failure;
    await _db.runTransaction((tx) async {
      failure = null;
      final slot = await tx.get(slotRef);
      if (slot.exists) {
        failure = const SlotTakenException();
        return;
      }
      final limit = await tx.get(limitRef);
      final count = (limit.data()?['count'] as num?)?.toInt() ?? 0;
      if (count >= maxPerDay) {
        failure = DailyLimitException(maxPerDay);
        return;
      }
      tx.set(slotRef, {
        'courtId': booking.courtId,
        'date': booking.date,
        'hour': booking.hour,
        'bookingId': booking.id,
        'clientKey': uid,
      });
      tx.set(limitRef, {'count': count + 1, 'date': booking.date});
      tx.set(bookingRef, booking.toMap());
    });
    if (failure != null) throw failure!;
    return booking;
  }

  @override
  Future<List<Booking>> listByClientKey(String clientKey) async {
    final snap =
        await _bookings.where('clientKey', isEqualTo: clientKey).get();
    return snap.docs.map((d) => Booking.fromMap(d.id, d.data())).toList();
  }

  @override
  Future<List<Booking>> listByPeriod(String startDate, String endDate) async {
    final snap = await _bookings
        .where('date', isGreaterThanOrEqualTo: startDate)
        .where('date', isLessThanOrEqualTo: endDate)
        .get();
    return snap.docs.map((d) => Booking.fromMap(d.id, d.data())).toList();
  }

  @override
  Future<void> cancelBooking(Booking booking) async {
    final bookingRef = _bookings.doc(booking.id);
    final slotRef = _slots.doc(booking.slotKey);
    final limitRef =
        _dailyLimits.doc('${booking.clientPhone}_${booking.date}');

    await _db.runTransaction((tx) async {
      final current = await tx.get(bookingRef);
      if (!current.exists || current.data()?['status'] != 'active') return;
      final limit = await tx.get(limitRef);
      final count = (limit.data()?['count'] as num?)?.toInt() ?? 0;

      tx.update(bookingRef, {
        'status': BookingStatus.cancelled.name,
        'cancelledAtMs': DateTime.now().toUtc().millisecondsSinceEpoch,
      });
      tx.delete(slotRef);
      if (limit.exists) {
        tx.update(limitRef, {'count': count > 0 ? count - 1 : 0});
      }
    });
  }

  @override
  Future<bool> courtHasFutureBookings(String courtId, String fromDate) async {
    final snap = await _slots.where('courtId', isEqualTo: courtId).get();
    return snap.docs
        .any((d) => (d.data()['date'] as String).compareTo(fromDate) >= 0);
  }

  // ------------------------------------------------------------ autenticação

  Future<User?> _currentUser() async {
    // No navegador a sessão é restaurada de forma assíncrona.
    return _auth.currentUser ?? await _auth.authStateChanges().first;
  }

  @override
  Future<String> clientKey() async {
    final user = await _currentUser();
    if (user != null) return user.uid;
    final cred = await _auth.signInAnonymously();
    return cred.user!.uid;
  }

  @override
  Future<bool> isOwnerSignedIn() async {
    final user = await _currentUser();
    if (user == null || user.isAnonymous) return false;
    final owner = await _db.collection('owners').doc(user.uid).get();
    return owner.exists;
  }

  @override
  Future<void> signInOwner(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final owner = await _db.collection('owners').doc(cred.user!.uid).get();
      if (!owner.exists) {
        await _auth.signOut();
        throw const AuthException('Este usuário não é proprietário do espaço.');
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') {
        throw const AuthException('Sem conexão. Tente novamente.');
      }
      throw const AuthException('E-mail ou senha incorretos');
    }
  }

  @override
  Future<void> signOutOwner() => _auth.signOut();
}
