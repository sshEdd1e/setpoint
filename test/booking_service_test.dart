import 'package:flutter_test/flutter_test.dart';
import 'package:setpoint/data/local/local_backend.dart';
import 'package:setpoint/data/repositories.dart';
import 'package:setpoint/models/booking.dart';
import 'package:setpoint/models/court.dart';
import 'package:setpoint/services/booking_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Testes de integração do serviço com o armazenamento local
/// (cenários BDD do Documento de Visão).
void main() {
  late LocalBackend backend;
  late BookingService service;
  late Court court;
  final now = DateTime(2026, 12, 4, 9, 0);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    backend = LocalBackend(await SharedPreferences.getInstance());
    await backend.ensureSeeded(withBookings: false);
    service = BookingService(
      courts: backend,
      bookings: backend,
      auth: backend,
      clock: () => now,
    );
    court = (await service.availableCourts()).first;
  });

  Future<Booking> book(int hour, {String phone = '31999990000', String date = '2026-12-05'}) =>
      service.book(
        court: court,
        date: date,
        hour: hour,
        clientName: 'Ana Souza',
        clientPhone: phone,
      );

  test('cliente agenda um horário livre e ele passa a constar como ocupado', () async {
    final booking = await book(10);
    expect(booking.id, isNotEmpty);
    expect(booking.isActive, isTrue);
    final slots = await service.slots(court, '2026-12-05');
    expect(slots.firstWhere((s) => s.hour == 10).isFree, isFalse);
  });

  test('não permite duas reservas no mesmo horário da mesma quadra', () async {
    await book(10);
    await expectLater(
      () => book(10, phone: '31988887777'),
      throwsA(isA<SlotTakenException>()),
    );
  });

  test('limite de 2 horários por dia para o mesmo telefone', () async {
    await book(10);
    await book(11);
    await expectLater(() => book(12), throwsA(isA<DailyLimitException>()));
    // Em outro dia o limite recomeça.
    final other = await book(12, date: '2026-12-06');
    expect(other.isActive, isTrue);
  });

  test('cancelar libera o horário e o limite diário', () async {
    final first = await book(10);
    await book(11);
    await service.cancel(first);
    final again = await book(10, phone: '31999990000');
    expect(again.isActive, isTrue);
  });

  test('cliente vê apenas as próprias reservas', () async {
    await book(10);
    final mine = await service.myBookings();
    expect(mine.length, 1);
    expect(mine.first.clientName, 'Ana Souza');
  });

  test('não agenda sem nome completo ou telefone válido', () async {
    await expectLater(
      () => service.book(
        court: court,
        date: '2026-12-05',
        hour: 10,
        clientName: 'Ana',
        clientPhone: '31999990000',
      ),
      throwsA(isA<BookingException>()),
    );
    await expectLater(
      () => service.book(
        court: court,
        date: '2026-12-05',
        hour: 10,
        clientName: 'Ana Souza',
        clientPhone: '123',
      ),
      throwsA(isA<BookingException>()),
    );
  });

  test('não agenda horário que já passou nem quadra indisponível', () async {
    await expectLater(() => book(8, date: '2026-12-04'), throwsA(isA<BookingException>()));
    final inactive = await service.saveCourt(court.copyWith(active: false));
    await expectLater(
      () => service.book(
        court: inactive,
        date: '2026-12-05',
        hour: 10,
        clientName: 'Ana Souza',
        clientPhone: '31999990000',
      ),
      throwsA(isA<BookingException>()),
    );
  });

  test('quadra indisponível não aparece para o cliente', () async {
    final before = (await service.availableCourts()).length;
    await service.saveCourt(court.copyWith(active: false));
    expect((await service.availableCourts()).length, before - 1);
  });

  test('não exclui quadra com agendamento futuro', () async {
    await book(10);
    await expectLater(() => service.deleteCourt(court), throwsA(isA<BookingException>()));
  });

  test('proprietário cadastra e exclui quadra sem agendamentos', () async {
    final created = await service.saveCourt(const Court(
      id: '',
      name: 'Quadra Nova',
      surface: 'Saibro',
      pricePerHour: 50,
    ));
    expect(created.id, isNotEmpty);
    await service.deleteCourt(created);
    final all = await service.allCourts();
    expect(all.any((c) => c.id == created.id), isFalse);
  });

  test('cliente só cancela reserva ativa que ainda não começou (RN09)', () async {
    final future = await book(10);
    expect(service.canClientCancel(future), isTrue);
    expect(
      service.canClientCancel(future.copyWith(status: BookingStatus.cancelled)),
      isFalse,
    );
    final started = Booking(
      id: 'passada',
      courtId: court.id,
      courtName: court.name,
      date: '2026-12-04',
      hour: 8,
      clientName: 'Ana Souza',
      clientPhone: '31999990000',
      clientKey: 'k',
      price: 80,
      createdAt: DateTime.utc(2026, 12, 1),
    );
    expect(service.canClientCancel(started), isFalse);
  });

  test('login do proprietário', () async {
    await expectLater(
      () => backend.signInOwner('admin@setpoint.app', 'errada'),
      throwsA(isA<AuthException>()),
    );
    await backend.signInOwner('admin@setpoint.app', 'setpoint123');
    expect(await backend.isOwnerSignedIn(), isTrue);
    await backend.signOutOwner();
    expect(await backend.isOwnerSignedIn(), isFalse);
  });
}
