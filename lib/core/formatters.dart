import 'package:intl/intl.dart';

/// Datas de agendamento são guardadas como texto `yyyy-MM-dd`, no horário
/// local do clube (Brasília). Isso evita problemas de fuso (RNF06) e permite
/// ordenar e filtrar por período comparando texto.
String dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Converte `yyyy-MM-dd` em [DateTime] local (meia-noite).
DateTime parseDateKey(String key) {
  final parts = key.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

/// Data no padrão brasileiro: `04/12/2026`.
String formatDateBr(String key) {
  final d = parseDateKey(key);
  final dd = d.day.toString().padLeft(2, '0');
  final mm = d.month.toString().padLeft(2, '0');
  return '$dd/$mm/${d.year}';
}

const _weekdays = ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'];

/// Dia da semana abreviado em português (`seg`, `ter`, ...).
String weekdayShort(String key) => _weekdays[parseDateKey(key).weekday - 1];

/// Ex.: `qui, 04/12/2026`.
String formatDateLong(String key) => '${weekdayShort(key)}, ${formatDateBr(key)}';

/// Ex.: `08:00`.
String formatHour(int hour) => '${hour.toString().padLeft(2, '0')}:00';

/// Ex.: `08:00 – 09:00` (cada agendamento dura 1 hora).
String formatSlot(int hour) => '${formatHour(hour)} – ${formatHour(hour + 1)}';

final NumberFormat _money = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');

/// Ex.: `R$ 80,00`.
String formatMoney(double value) => _money.format(value);

/// Mantém apenas os dígitos de um texto (usado para telefones).
String onlyDigits(String value) => value.replaceAll(RegExp(r'[^0-9]'), '');

/// Ex.: `(31) 99999-0000` ou `(31) 3333-0000`.
String formatPhone(String value) {
  final d = onlyDigits(value);
  if (d.length == 11) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 7)}-${d.substring(7)}';
  }
  if (d.length == 10) {
    return '(${d.substring(0, 2)}) ${d.substring(2, 6)}-${d.substring(6)}';
  }
  return value;
}

/// Remove espaços repetidos de um nome.
String normalizeName(String value) =>
    value.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).join(' ');
