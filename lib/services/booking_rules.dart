import '../core/formatters.dart';
import '../models/court.dart';

enum SlotStatus { free, booked, past }

class Slot {
  const Slot(this.hour, this.status);
  final int hour;
  final SlotStatus status;
  bool get isFree => status == SlotStatus.free;
}

/// Regras de negócio do agendamento (sem dependência de banco ou tela,
/// para poderem ser testadas isoladamente).
class BookingRules {
  BookingRules._();

  /// RN01 – Cada agendamento dura exatamente 1 hora.
  static const int slotDurationHours = 1;

  /// RN02 – Cada cliente (telefone) pode agendar no máximo 2 horários por dia.
  static const int maxBookingsPerDay = 2;

  /// RN05 (premissa) – Agendamentos com até 14 dias de antecedência.
  static const int maxDaysAhead = 14;

  /// Todos os horários de funcionamento da quadra.
  static List<int> allHours(Court court) => [
        for (var h = court.openHour; h < court.closeHour; h += slotDurationHours) h,
      ];

  /// Situação de cada horário da quadra na data informada.
  /// RN03 – um horário reservado não pode ser reservado de novo;
  /// RN04 – horários que já começaram não podem ser reservados.
  static List<Slot> slotsFor({
    required Court court,
    required String date,
    required Set<int> bookedHours,
    required DateTime now,
  }) {
    final today = dateKey(now);
    return [
      for (final h in allHours(court))
        if (bookedHours.contains(h))
          Slot(h, SlotStatus.booked)
        else if (date.compareTo(today) < 0 || (date == today && h <= now.hour))
          Slot(h, SlotStatus.past)
        else
          Slot(h, SlotStatus.free),
    ];
  }

  /// Datas que o cliente pode escolher (hoje + [maxDaysAhead] dias).
  static List<String> bookableDates(DateTime now) => [
        for (var i = 0; i <= maxDaysAhead; i++)
          dateKey(DateTime(now.year, now.month, now.day + i)),
      ];

  static bool isDateBookable(String date, DateTime now) =>
      bookableDates(now).contains(date);
}
