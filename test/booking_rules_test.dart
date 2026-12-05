import 'package:flutter_test/flutter_test.dart';
import 'package:setpoint/core/formatters.dart';
import 'package:setpoint/core/validators.dart';
import 'package:setpoint/models/court.dart';
import 'package:setpoint/services/booking_rules.dart';

void main() {
  const court = Court(
    id: 'q1',
    name: 'Quadra 1',
    surface: 'Saibro',
    pricePerHour: 80,
    openHour: 6,
    closeHour: 23,
  );

  group('Horários (RN01, RN03, RN04)', () {
    test('quadra das 06h às 23h tem 17 horários de 1 hora', () {
      final hours = BookingRules.allHours(court);
      expect(hours.length, 17);
      expect(hours.first, 6);
      expect(hours.last, 22);
    });

    test('horário reservado aparece como ocupado', () {
      final slots = BookingRules.slotsFor(
        court: court,
        date: '2026-12-10',
        bookedHours: {8, 9},
        now: DateTime(2026, 12, 4, 10),
      );
      expect(slots.firstWhere((s) => s.hour == 8).status, SlotStatus.booked);
      expect(slots.firstWhere((s) => s.hour == 10).status, SlotStatus.free);
    });

    test('no dia de hoje, horários que já começaram ficam encerrados', () {
      final slots = BookingRules.slotsFor(
        court: court,
        date: '2026-12-04',
        bookedHours: {},
        now: DateTime(2026, 12, 4, 14, 30),
      );
      expect(slots.firstWhere((s) => s.hour == 14).status, SlotStatus.past);
      expect(slots.firstWhere((s) => s.hour == 15).status, SlotStatus.free);
    });

    test('datas reserváveis: hoje + 14 dias', () {
      final now = DateTime(2026, 12, 4, 9);
      final dates = BookingRules.bookableDates(now);
      expect(dates.length, 15);
      expect(dates.first, '2026-12-04');
      expect(dates.last, '2026-12-18');
      expect(BookingRules.isDateBookable('2026-12-03', now), isFalse);
      expect(BookingRules.isDateBookable('2026-12-19', now), isFalse);
    });

    test('limite diário é de 2 horários', () {
      expect(BookingRules.maxBookingsPerDay, 2);
    });
  });

  group('Validações do formulário', () {
    test('nome completo exige nome e sobrenome', () {
      expect(validateFullName(''), isNotNull);
      expect(validateFullName('Ana'), isNotNull);
      expect(validateFullName('Ana Souza'), isNull);
      expect(validateFullName('  Ana   Maria  Souza '), isNull);
    });

    test('telefone exige DDD + número', () {
      expect(validatePhone(''), isNotNull);
      expect(validatePhone('99999-0000'), isNotNull);
      expect(validatePhone('(31) 99999-0000'), isNull);
      expect(validatePhone('3133330000'), isNull);
    });

    test('e-mail', () {
      expect(validateEmail('admin@setpoint.app'), isNull);
      expect(validateEmail('admin'), isNotNull);
    });
  });

  group('Formatação', () {
    test('datas e horários', () {
      expect(dateKey(DateTime(2026, 1, 5)), '2026-01-05');
      expect(formatDateBr('2026-12-04'), '04/12/2026');
      expect(weekdayShort('2026-12-04'), 'sex');
      expect(formatSlot(8), '08:00 – 09:00');
    });

    test('telefone', () {
      expect(onlyDigits('(31) 99999-0000'), '31999990000');
      expect(formatPhone('31999990000'), '(31) 99999-0000');
      expect(formatPhone('3133330000'), '(31) 3333-0000');
    });
  });
}
