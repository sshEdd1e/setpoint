import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../models/booking.dart';
import '../../services/booking_service.dart';
import '../../widgets/feedback.dart';
import '../../widgets/page_body.dart';

/// Consulta dos agendamentos de um dia (história 4).
class BookingsTab extends StatefulWidget {
  const BookingsTab({super.key});

  @override
  State<BookingsTab> createState() => _BookingsTabState();
}

class _BookingsTabState extends State<BookingsTab> {
  late DateTime _day;
  bool _showCancelled = false;
  late Future<List<Booking>> _bookings;

  BookingService get _service => Provider.of<BookingService>(context, listen: false);

  @override
  void initState() {
    super.initState();
    final now = _service.now();
    _day = DateTime(now.year, now.month, now.day);
    _load();
  }

  void _load() {
    final key = dateKey(_day);
    _bookings = _service.bookingsInPeriod(key, key);
  }

  void _changeDay(int delta) => setState(() {
        _day = DateTime(_day.year, _day.month, _day.day + delta);
        _load();
      });

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked == null) return;
    setState(() {
      _day = picked;
      _load();
    });
  }

  Future<void> _cancel(Booking b) async {
    final ok = await confirmDialog(
      context,
      title: 'Cancelar agendamento?',
      message: '${b.clientName} • ${formatPhone(b.clientPhone)}\n'
          '${b.courtName} • ${formatSlot(b.hour)}\n\n'
          'Avise o cliente pelo telefone informado.',
      confirmLabel: 'Cancelar agendamento',
    );
    if (!ok || !mounted) return;
    try {
      await _service.cancel(b);
      if (mounted) showSnack(context, 'Agendamento cancelado.');
    } catch (e) {
      if (mounted) showSnack(context, 'Erro: $e', error: true);
    }
    if (mounted) setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    final key = dateKey(_day);
    return ListView(
      children: [
        PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Agendamentos',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  IconButton(
                    tooltip: 'Dia anterior',
                    onPressed: () => _changeDay(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  OutlinedButton.icon(
                    onPressed: _pickDay,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(formatDateLong(key)),
                  ),
                  IconButton(
                    tooltip: 'Próximo dia',
                    onPressed: () => _changeDay(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                  FilterChip(
                    label: const Text('Mostrar cancelados'),
                    selected: _showCancelled,
                    onSelected: (v) => setState(() => _showCancelled = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FutureBuilder<List<Booking>>(
                future: _bookings,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LoadingState();
                  }
                  if (snapshot.hasError) {
                    return ErrorState(
                      error: snapshot.error,
                      onRetry: () => setState(_load),
                    );
                  }
                  final list = (snapshot.data ?? [])
                      .where((b) => _showCancelled || b.isActive)
                      .toList();
                  if (list.isEmpty) {
                    return const EmptyState(
                      icon: Icons.event_busy,
                      message: 'Nenhuma reserva ativa.',
                    );
                  }
                  return Column(
                    children: [
                      for (final b in list)
                        Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(b.hour.toString().padLeft(2, '0')),
                            ),
                            title: Text('${formatSlot(b.hour)} • ${b.courtName}'),
                            subtitle: Text(
                              '${b.clientName} • ${formatPhone(b.clientPhone)}'
                              '${b.isActive ? '' : ' • CANCELADO'}',
                            ),
                            trailing: b.isActive
                                ? IconButton(
                                    tooltip: 'Cancelar agendamento',
                                    icon: const Icon(Icons.cancel_outlined),
                                    onPressed: () => _cancel(b),
                                  )
                                : null,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
