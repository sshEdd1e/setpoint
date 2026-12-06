import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../models/booking.dart';
import '../../services/booking_service.dart';
import '../../widgets/feedback.dart';
import '../../widgets/page_body.dart';

/// "Minhas reservas": o cliente consulta e cancela as reservas feitas
/// neste navegador, sem precisar de conta (história 1).
class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  late Future<List<Booking>> _bookings;

  BookingService get _service => Provider.of<BookingService>(context, listen: false);

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _bookings = _service.myBookings();
  }

  Future<void> _cancel(Booking booking) async {
    final ok = await confirmDialog(
      context,
      title: 'Cancelar reserva?',
      message: '${booking.courtName}\n'
          '${formatDateLong(booking.date)} • ${formatSlot(booking.hour)}',
      confirmLabel: 'Cancelar reserva',
    );
    if (!ok || !mounted) return;
    try {
      await _service.cancel(booking);
      if (!mounted) return;
      showSnack(context, 'Reserva cancelada. O horário foi liberado.');
    } catch (e) {
      if (!mounted) return;
      showSnack(context, 'Não foi possível cancelar: $e', error: true);
    }
    setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minhas reservas')),
      body: ListView(
        children: [
          PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Aqui aparecem as reservas feitas neste navegador. '
                  'Para reagendar, cancele a reserva e escolha um novo horário.',
                ),
                const SizedBox(height: 16),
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
                    final list = snapshot.data ?? [];
                    final hasActive = list.any(_service.canClientCancel);
                    return Column(
                      children: [
                        if (!hasActive)
                          const EmptyState(
                            icon: Icons.event_available,
                            message: 'Nenhuma reserva ativa.',
                          ),
                        for (final b in list) _BookingTile(
                          booking: b,
                          canCancel: _service.canClientCancel(b),
                          onCancel: () => _cancel(b),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingTile extends StatelessWidget {
  const _BookingTile({
    required this.booking,
    required this.canCancel,
    required this.onCancel,
  });

  final Booking booking;
  final bool canCancel;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final String status;
    if (!booking.isActive) {
      status = 'Cancelada';
    } else if (canCancel) {
      status = 'Confirmada';
    } else {
      status = 'Realizada';
    }
    return Card(
      child: ListTile(
        leading: Icon(
          booking.isActive ? Icons.event_available : Icons.event_busy,
        ),
        title: Text(booking.courtName),
        subtitle: Text(
          '${formatDateLong(booking.date)} • ${formatSlot(booking.hour)}\n'
          'Código ${booking.code} • $status',
        ),
        isThreeLine: true,
        trailing: canCancel
            ? OutlinedButton(onPressed: onCancel, child: const Text('Cancelar'))
            : null,
      ),
    );
  }
}
