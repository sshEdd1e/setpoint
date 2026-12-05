import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/booking.dart';
import '../../models/court.dart';
import '../repositories.dart';
import 'seed.dart';

/// Implementação local dos repositórios, gravada no armazenamento do
/// navegador (`localStorage` via shared_preferences).
///
/// Serve para demonstrar e testar o sistema sem depender do Firebase
/// (resposta ao risco R08 – indisponibilidade de serviços externos).
class LocalBackend implements CourtRepository, BookingRepository, AuthRepository {
  LocalBackend(
    this._prefs, {
    this.ownerEmail = const String.fromEnvironment(
      'LOCAL_OWNER_EMAIL',
      defaultValue: 'admin@setpoint.app',
    ),
    this.ownerPassword = const String.fromEnvironment(
      'LOCAL_OWNER_PASSWORD',
      defaultValue: 'setpoint123',
    ),
  });

  final SharedPreferences _prefs;

  /// Credenciais do proprietário no modo demonstração. NÃO são credenciais
  /// reais: no modo Firebase o login é feito pelo Firebase Authentication.
  final String ownerEmail;
  final String ownerPassword;

  static const _courtsKey = 'setpoint.courts';
  static const _bookingsKey = 'setpoint.bookings';
  static const _clientKeyKey = 'setpoint.clientKey';
  static const _ownerSessionKey = 'setpoint.ownerSession';
  static const _seededKey = 'setpoint.seeded';

  final _random = Random();

  /// Popula dados fictícios na primeira execução.
  Future<void> ensureSeeded({bool withBookings = true}) async {
    if (_prefs.getBool(_seededKey) ?? false) return;
    await _writeCourts(seedCourts());
    await _writeBookings(withBookings ? seedBookings(DateTime.now()) : []);
    await _prefs.setBool(_seededKey, true);
  }

  String _newId() =>
      DateTime.now().microsecondsSinceEpoch.toRadixString(36) +
      _random.nextInt(0x7fffffff).toRadixString(36);

  // ---------------------------------------------------------------- quadras

  List<Court> _readCourts() {
    final raw = _prefs.getString(_courtsKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((item) {
      final map = item as Map<String, dynamic>;
      return Court.fromMap(map['id'] as String, map);
    }).toList();
  }

  Future<void> _writeCourts(List<Court> courts) => _prefs.setString(
        _courtsKey,
        jsonEncode([
          for (final c in courts) {'id': c.id, ...c.toMap()},
        ]),
      );

  @override
  Future<List<Court>> listCourts({bool onlyActive = false}) async {
    final courts = _readCourts().where((c) => !onlyActive || c.active).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return courts;
  }

  @override
  Future<Court> saveCourt(Court court) async {
    final courts = _readCourts();
    if (court.id.isEmpty) {
      final created = court.copyWith(id: _newId());
      courts.add(created);
      await _writeCourts(courts);
      return created;
    }
    final index = courts.indexWhere((c) => c.id == court.id);
    if (index < 0) {
      courts.add(court);
    } else {
      courts[index] = court;
    }
    await _writeCourts(courts);
    return court;
  }

  @override
  Future<void> deleteCourt(String courtId) async {
    final courts = _readCourts()..removeWhere((c) => c.id == courtId);
    await _writeCourts(courts);
  }

  // --------------------------------------------------------------- reservas

  List<Booking> _readBookings() {
    final raw = _prefs.getString(_bookingsKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((item) {
      final map = item as Map<String, dynamic>;
      return Booking.fromMap(map['id'] as String, map);
    }).toList();
  }

  Future<void> _writeBookings(List<Booking> bookings) => _prefs.setString(
        _bookingsKey,
        jsonEncode([
          for (final b in bookings) {'id': b.id, ...b.toMap()},
        ]),
      );

  @override
  Future<Set<int>> bookedHours(String courtId, String date) async {
    return _readBookings()
        .where((b) => b.isActive && b.courtId == courtId && b.date == date)
        .map((b) => b.hour)
        .toSet();
  }

  @override
  Future<Booking> createBooking(Booking draft, {required int maxPerDay}) async {
    final all = _readBookings();
    if (all.any((b) => b.isActive && b.slotKey == draft.slotKey)) {
      throw const SlotTakenException();
    }
    final sameDay = all.where((b) =>
        b.isActive && b.clientPhone == draft.clientPhone && b.date == draft.date);
    if (sameDay.length >= maxPerDay) throw DailyLimitException(maxPerDay);

    final saved = draft.copyWith(id: _newId());
    all.add(saved);
    await _writeBookings(all);
    return saved;
  }

  @override
  Future<List<Booking>> listByClientKey(String clientKey) async =>
      _readBookings().where((b) => b.clientKey == clientKey).toList();

  @override
  Future<List<Booking>> listByPeriod(String startDate, String endDate) async =>
      _readBookings()
          .where((b) =>
              b.date.compareTo(startDate) >= 0 && b.date.compareTo(endDate) <= 0)
          .toList();

  @override
  Future<void> cancelBooking(Booking booking) async {
    final all = _readBookings();
    final index = all.indexWhere((b) => b.id == booking.id);
    if (index < 0) return;
    all[index] = all[index].copyWith(status: BookingStatus.cancelled);
    await _writeBookings(all);
  }

  @override
  Future<bool> courtHasFutureBookings(String courtId, String fromDate) async =>
      _readBookings().any((b) =>
          b.isActive && b.courtId == courtId && b.date.compareTo(fromDate) >= 0);

  // ------------------------------------------------------------ autenticação

  @override
  Future<String> clientKey() async {
    final existing = _prefs.getString(_clientKeyKey);
    if (existing != null) return existing;
    final key = 'local-${_newId()}';
    await _prefs.setString(_clientKeyKey, key);
    return key;
  }

  @override
  Future<bool> isOwnerSignedIn() async =>
      _prefs.getBool(_ownerSessionKey) ?? false;

  @override
  Future<void> signInOwner(String email, String password) async {
    final ok = email.trim().toLowerCase() == ownerEmail.toLowerCase() &&
        password == ownerPassword;
    if (!ok) throw const AuthException('E-mail ou senha incorretos');
    await _prefs.setBool(_ownerSessionKey, true);
  }

  @override
  Future<void> signOutOwner() => _prefs.setBool(_ownerSessionKey, false);
}
