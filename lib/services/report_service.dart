import '../core/formatters.dart';
import '../models/booking.dart';

/// Resumo de locações de um cliente no período.
class ClientSummary {
  const ClientSummary({
    required this.name,
    required this.phone,
    required this.count,
    required this.total,
  });

  final String name;
  final String phone;
  final int count;
  final double total;
}

/// Relatório de locações por período (história do proprietário:
/// "gerar relatórios das locações, informando período e identificando os
/// respectivos clientes").
class RentalReport {
  RentalReport._({
    required this.startDate,
    required this.endDate,
    required this.bookings,
    required this.clients,
    required this.perCourt,
  });

  /// Monta o relatório a partir das reservas do período.
  /// Por padrão considera apenas locações ativas (não canceladas).
  factory RentalReport.build({
    required String startDate,
    required String endDate,
    required List<Booking> bookings,
    String? courtId,
    bool includeCancelled = false,
  }) {
    final filtered = bookings
        .where((b) => courtId == null || b.courtId == courtId)
        .where((b) => includeCancelled || b.isActive)
        .toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

    final byClient = <String, List<Booking>>{};
    final perCourt = <String, int>{};
    for (final b in filtered.where((b) => b.isActive)) {
      byClient.putIfAbsent(b.clientPhone, () => []).add(b);
      perCourt[b.courtName] = (perCourt[b.courtName] ?? 0) + 1;
    }

    final clients = byClient.entries
        .map((e) => ClientSummary(
              name: e.value.last.clientName,
              phone: e.key,
              count: e.value.length,
              total: e.value.fold(0.0, (sum, b) => sum + b.price),
            ))
        .toList()
      ..sort((a, b) {
        final c = b.count.compareTo(a.count);
        return c != 0 ? c : a.name.compareTo(b.name);
      });

    return RentalReport._(
      startDate: startDate,
      endDate: endDate,
      bookings: filtered,
      clients: clients,
      perCourt: perCourt,
    );
  }

  final String startDate;
  final String endDate;

  /// Locações listadas no relatório (ordenadas por data/hora).
  final List<Booking> bookings;

  /// Clientes com locações ativas no período (mais frequentes primeiro).
  final List<ClientSummary> clients;

  /// Quantidade de locações ativas por quadra.
  final Map<String, int> perCourt;

  int get totalRentals => bookings.where((b) => b.isActive).length;

  int get cancelledCount => bookings.where((b) => !b.isActive).length;

  double get revenue =>
      bookings.where((b) => b.isActive).fold(0.0, (sum, b) => sum + b.price);

  /// Exporta em CSV (separador `;`, padrão do Excel em português).
  String toCsv() {
    final buffer = StringBuffer()
      ..writeln('Data;Horario;Quadra;Cliente;Telefone;Valor;Situacao');
    for (final b in bookings) {
      buffer.writeln([
        formatDateBr(b.date),
        formatSlot(b.hour),
        b.courtName,
        b.clientName,
        formatPhone(b.clientPhone),
        b.price.toStringAsFixed(2).replaceAll('.', ','),
        b.isActive ? 'Ativa' : 'Cancelada',
      ].join(';'));
    }
    return buffer.toString();
  }
}
