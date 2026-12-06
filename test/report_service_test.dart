import 'package:flutter_test/flutter_test.dart';
import 'package:setpoint/models/booking.dart';
import 'package:setpoint/services/report_service.dart';

Booking _b(String id, String phone, String name, String court, double price,
        {BookingStatus status = BookingStatus.active, int hour = 10}) =>
    Booking(
      id: id,
      courtId: court,
      courtName: 'Quadra $court',
      date: '2026-12-0${id.length}',
      hour: hour,
      clientName: name,
      clientPhone: phone,
      clientKey: 'k',
      price: price,
      status: status,
      createdAt: DateTime.utc(2026, 12, 1),
    );

void main() {
  final bookings = [
    _b('1', '31999990001', 'Ana Souza', 'a', 80),
    _b('22', '31999990001', 'Ana Souza', 'b', 70),
    _b('333', '31999990002', 'Bruno Lima', 'a', 80),
    _b('4444', '31999990003', 'Carla Mendes', 'a', 80,
        status: BookingStatus.cancelled),
  ];

  test('totaliza locações ativas, receita e clientes', () {
    final report = RentalReport.build(
      startDate: '2026-12-01',
      endDate: '2026-12-31',
      bookings: bookings,
    );
    expect(report.totalRentals, 3);
    expect(report.revenue, 230);
    expect(report.clients.length, 2);
    expect(report.clients.first.name, 'Ana Souza');
    expect(report.clients.first.count, 2);
    expect(report.clients.first.total, 150);
  });

  test('filtra por quadra', () {
    final report = RentalReport.build(
      startDate: '2026-12-01',
      endDate: '2026-12-31',
      bookings: bookings,
      courtId: 'a',
    );
    expect(report.totalRentals, 2);
    expect(report.perCourt['Quadra a'], 2);
  });

  test('cancelados entram só quando solicitado e não somam receita', () {
    final report = RentalReport.build(
      startDate: '2026-12-01',
      endDate: '2026-12-31',
      bookings: bookings,
      includeCancelled: true,
    );
    expect(report.bookings.length, 4);
    expect(report.cancelledCount, 1);
    expect(report.revenue, 230);
  });

  test('exporta CSV com cabeçalho e uma linha por locação', () {
    final report = RentalReport.build(
      startDate: '2026-12-01',
      endDate: '2026-12-31',
      bookings: bookings,
    );
    final lines = report.toCsv().trim().split('\n');
    expect(lines.first, startsWith('Data;Horario;Quadra;Cliente'));
    expect(lines.length, 4);
    expect(lines[1], contains('Ana Souza'));
  });
}
