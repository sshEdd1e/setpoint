import '../core/formatters.dart';
import '../core/validators.dart';
import '../data/repositories.dart';
import '../models/booking.dart';
import '../models/court.dart';
import 'booking_rules.dart';

/// Camada de serviço: aplica as regras de negócio e conversa com os
/// repositórios. As telas usam apenas este serviço.
class BookingService {
  BookingService({
    required this.courts,
    required this.bookings,
    required this.auth,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final CourtRepository courts;
  final BookingRepository bookings;
  final AuthRepository auth;
  final DateTime Function() _clock;

  DateTime now() => _clock();

  // ------------------------------------------------------------- cliente

  /// Quadras disponibilizadas pelo proprietário.
  Future<List<Court>> availableCourts() => courts.listCourts(onlyActive: true);

  Future<List<Slot>> slots(Court court, String date) async {
    final booked = await bookings.bookedHours(court.id, date);
    return BookingRules.slotsFor(
      court: court,
      date: date,
      bookedHours: booked,
      now: _clock(),
    );
  }

  Future<Booking> book({
    required Court court,
    required String date,
    required int hour,
    required String clientName,
    required String clientPhone,
  }) async {
    final nameError = validateFullName(clientName);
    if (nameError != null) throw BookingException(nameError);
    final phoneError = validatePhone(clientPhone);
    if (phoneError != null) throw BookingException(phoneError);

    final now = _clock();
    if (!court.active) {
      throw const BookingException('Esta quadra não está disponível.');
    }
    if (!BookingRules.isDateBookable(date, now)) {
      throw const BookingException(
        'Escolha uma data entre hoje e os próximos '
        '${BookingRules.maxDaysAhead} dias.',
      );
    }
    final slot = BookingRules.slotsFor(
      court: court,
      date: date,
      bookedHours: const {},
      now: now,
    ).where((s) => s.hour == hour);
    if (slot.isEmpty) {
      throw const BookingException('Horário fora do funcionamento da quadra.');
    }
    if (slot.first.status == SlotStatus.past) {
      throw const BookingException('Este horário já passou.');
    }

    final draft = Booking(
      id: '',
      courtId: court.id,
      courtName: court.name,
      date: date,
      hour: hour,
      clientName: normalizeName(clientName),
      clientPhone: onlyDigits(clientPhone),
      clientKey: await auth.clientKey(),
      price: court.pricePerHour,
      createdAt: now.toUtc(),
    );
    return bookings.createBooking(
      draft,
      maxPerDay: BookingRules.maxBookingsPerDay,
    );
  }

  /// Reservas feitas neste navegador: próximas ativas primeiro.
  Future<List<Booking>> myBookings() async {
    final key = await auth.clientKey();
    final list = await bookings.listByClientKey(key);
    final now = _clock();
    int rank(Booking b) =>
        b.isActive && b.startsAt.isAfter(now) ? 0 : (b.isActive ? 1 : 2);
    list.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      if (r != 0) return r;
      return a.startsAt.compareTo(b.startsAt);
    });
    return list;
  }

  /// O cliente só cancela reservas que ainda não começaram.
  bool canClientCancel(Booking booking) =>
      booking.isActive && booking.startsAt.isAfter(_clock());

  Future<void> cancel(Booking booking) => bookings.cancelBooking(booking);

  // --------------------------------------------------------- proprietário

  Future<List<Court>> allCourts() => courts.listCourts();

  Future<Court> saveCourt(Court court) async {
    if (court.closeHour <= court.openHour) {
      throw const BookingException(
        'O horário de fechamento deve ser depois da abertura.',
      );
    }
    return courts.saveCourt(court);
  }

  /// Exclui a quadra (história 2). Para não deixar clientes sem quadra, a
  /// exclusão é bloqueada se houver reservas futuras ativas.
  Future<void> deleteCourt(Court court) async {
    final hasFuture =
        await bookings.courtHasFutureBookings(court.id, dateKey(_clock()));
    if (hasFuture) {
      throw const BookingException(
        'Esta quadra possui agendamentos futuros. Cancele-os ou desative a '
        'quadra em vez de excluí-la.',
      );
    }
    await courts.deleteCourt(court.id);
  }

  /// Agendamentos de um período, ordenados por data e hora.
  Future<List<Booking>> bookingsInPeriod(String start, String end) async {
    final list = await bookings.listByPeriod(start, end);
    list.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return list;
  }
}
