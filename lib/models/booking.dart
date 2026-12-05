import '../core/formatters.dart';

enum BookingStatus { active, cancelled }

/// Agendamento de 1 hora feito por um cliente (sem login).
class Booking {
  const Booking({
    required this.id,
    required this.courtId,
    required this.courtName,
    required this.date,
    required this.hour,
    required this.clientName,
    required this.clientPhone,
    required this.clientKey,
    required this.price,
    this.status = BookingStatus.active,
    required this.createdAt,
  });

  final String id;
  final String courtId;

  /// Nome da quadra no momento da reserva (mantém o histórico dos relatórios
  /// mesmo se a quadra for renomeada ou excluída).
  final String courtName;

  /// Data no formato `yyyy-MM-dd` (horário de Brasília).
  final String date;

  /// Hora de início (0–23). O agendamento dura 1 hora.
  final int hour;

  final String clientName;

  /// Telefone apenas com dígitos (DDD + número).
  final String clientPhone;

  /// Identificador anônimo do navegador que fez a reserva. Permite ao
  /// cliente ver e cancelar as próprias reservas sem criar conta.
  final String clientKey;

  /// Valor cobrado (copiado da quadra no momento da reserva).
  final double price;

  final BookingStatus status;

  /// Momento da criação, em UTC (RNF06).
  final DateTime createdAt;

  bool get isActive => status == BookingStatus.active;

  /// Chave única do horário: uma quadra só pode ter uma reserva ativa
  /// por data e hora.
  String get slotKey => slotKeyOf(courtId, date, hour);

  static String slotKeyOf(String courtId, String date, int hour) =>
      '${courtId}_${date}_$hour';

  /// Início do horário reservado (horário local).
  DateTime get startsAt {
    final d = parseDateKey(date);
    return DateTime(d.year, d.month, d.day, hour);
  }

  /// Código curto exibido ao cliente na confirmação.
  String get code =>
      (id.length <= 6 ? id : id.substring(id.length - 6)).toUpperCase();

  Booking copyWith({String? id, BookingStatus? status}) {
    return Booking(
      id: id ?? this.id,
      courtId: courtId,
      courtName: courtName,
      date: date,
      hour: hour,
      clientName: clientName,
      clientPhone: clientPhone,
      clientKey: clientKey,
      price: price,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'courtId': courtId,
        'courtName': courtName,
        'date': date,
        'hour': hour,
        'clientName': clientName,
        'clientPhone': clientPhone,
        'clientKey': clientKey,
        'price': price,
        'status': status.name,
        'createdAtMs': createdAt.toUtc().millisecondsSinceEpoch,
      };

  factory Booking.fromMap(String id, Map<String, dynamic> map) {
    return Booking(
      id: id,
      courtId: map['courtId'] as String? ?? '',
      courtName: map['courtName'] as String? ?? '',
      date: map['date'] as String? ?? '',
      hour: (map['hour'] as num?)?.toInt() ?? 0,
      clientName: map['clientName'] as String? ?? '',
      clientPhone: map['clientPhone'] as String? ?? '',
      clientKey: map['clientKey'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      status: map['status'] == BookingStatus.cancelled.name
          ? BookingStatus.cancelled
          : BookingStatus.active,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['createdAtMs'] as num?)?.toInt() ?? 0,
        isUtc: true,
      ),
    );
  }
}
