import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../models/booking.dart';
import '../../models/court.dart';
import '../../services/booking_rules.dart';
import '../../services/booking_service.dart';
import '../../widgets/feedback.dart';
import '../../widgets/page_body.dart';
import 'booking_form_dialog.dart';

/// Horários de uma quadra: o cliente escolhe a data e um horário livre.
class CourtScheduleScreen extends StatefulWidget {
  const CourtScheduleScreen({super.key, required this.court});

  final Court court;

  @override
  State<CourtScheduleScreen> createState() => _CourtScheduleScreenState();
}

class _CourtScheduleScreenState extends State<CourtScheduleScreen> {
  late final List<String> _dates;
  late String _selectedDate;
  late Future<List<Slot>> _slots;

  BookingService get _service => Provider.of<BookingService>(context, listen: false);

  @override
  void initState() {
    super.initState();
    _dates = BookingRules.bookableDates(_service.now());
    _selectedDate = _dates.first;
    _load();
  }

  void _load() {
    _slots = _service.slots(widget.court, _selectedDate);
  }

  Future<void> _book(int hour) async {
    final booking = await showDialog<Booking>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BookingFormDialog(
        service: _service,
        court: widget.court,
        date: _selectedDate,
        hour: hour,
      ),
    );
    if (!mounted) return;
    setState(_load);
    if (booking != null) await _showConfirmation(booking);
  }

  Future<void> _showConfirmation(Booking booking) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: const Text('Reserva confirmada!'),
        content: Text(
          '${booking.courtName}\n'
          '${formatDateLong(booking.date)} • ${formatSlot(booking.hour)}\n'
          '${booking.clientName} • ${formatPhone(booking.clientPhone)}\n\n'
          'Código: ${booking.code}\n'
          'Valor: ${formatMoney(booking.price)} (pago no local)',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final court = widget.court;
    return Scaffold(
      appBar: AppBar(title: Text(court.name)),
      body: ListView(
        children: [
          PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${court.surface} • ${formatMoney(court.pricePerHour)}/hora',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Text('1. Escolha a data',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _dates.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final date = _dates[i];
                      return Center(
                        child: ChoiceChip(
                          label: Text(
                            '${weekdayShort(date)} '
                            '${formatDateBr(date).substring(0, 5)}',
                          ),
                          selected: date == _selectedDate,
                          onSelected: (_) => setState(() {
                            _selectedDate = date;
                            _load();
                          }),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Text('2. Escolha um horário livre (1 hora)',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                FutureBuilder<List<Slot>>(
                  future: _slots,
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
                    final slots = snapshot.data ?? [];
                    if (!slots.any((s) => s.isFree)) {
                      return const EmptyState(
                        icon: Icons.event_busy,
                        message: 'Nenhum horário livre nesta data.',
                      );
                    }
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [for (final s in slots) _SlotButton(slot: s, onTap: _book)],
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Legenda: verde = livre • cinza = ocupado ou encerrado.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlotButton extends StatelessWidget {
  const _SlotButton({required this.slot, required this.onTap});

  final Slot slot;
  final void Function(int hour) onTap;

  @override
  Widget build(BuildContext context) {
    final label = formatHour(slot.hour);
    if (slot.isFree) {
      return FilledButton.tonal(
        onPressed: () => onTap(slot.hour),
        child: Text(label),
      );
    }
    return OutlinedButton(
      onPressed: null,
      child: Text(
        slot.status == SlotStatus.booked ? '$label · Ocupado' : '$label · Encerrado',
      ),
    );
  }
}
