import '../models/booking.dart';
import '../models/court.dart';

/// Contratos da camada de dados (padrão Controller-Service-Repository, RNF05).
/// Há duas implementações: `LocalBackend` (demonstração, sem internet) e
/// `FirebaseBackend` (Cloud Firestore + Firebase Authentication).

abstract class CourtRepository {
  Future<List<Court>> listCourts({bool onlyActive = false});

  /// Cria a quadra quando `court.id` está vazio; caso contrário, atualiza.
  Future<Court> saveCourt(Court court);

  Future<void> deleteCourt(String courtId);
}

abstract class BookingRepository {
  /// Horas já reservadas (ativas) de uma quadra em uma data.
  Future<Set<int>> bookedHours(String courtId, String date);

  /// Grava a reserva de forma atômica, garantindo que:
  /// * o horário da quadra ainda está livre ([SlotTakenException]);
  /// * o telefone não ultrapassou [maxPerDay] reservas na data
  ///   ([DailyLimitException]).
  Future<Booking> createBooking(Booking draft, {required int maxPerDay});

  /// Reservas feitas a partir deste navegador.
  Future<List<Booking>> listByClientKey(String clientKey);

  /// Reservas com data entre [startDate] e [endDate] (inclusive),
  /// no formato `yyyy-MM-dd`. Uso exclusivo do proprietário.
  Future<List<Booking>> listByPeriod(String startDate, String endDate);

  Future<void> cancelBooking(Booking booking);

  /// Indica se a quadra possui reservas ativas a partir de [fromDate].
  Future<bool> courtHasFutureBookings(String courtId, String fromDate);
}

abstract class AuthRepository {
  /// Identificador anônimo do cliente (não exige cadastro nem login).
  Future<String> clientKey();

  Future<bool> isOwnerSignedIn();

  /// Lança [AuthException] com a mensagem a ser exibida em caso de falha.
  Future<void> signInOwner(String email, String password);

  Future<void> signOutOwner();
}

/// Erro de regra de negócio com mensagem pronta para o usuário.
class BookingException implements Exception {
  const BookingException(this.message);
  final String message;

  @override
  String toString() => message;
}

class SlotTakenException extends BookingException {
  const SlotTakenException()
      : super('Este horário acabou de ser reservado por outro atleta.');
}

class DailyLimitException extends BookingException {
  const DailyLimitException(int max)
      : super('Limite de $max horários por dia atingido para este telefone.');
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
