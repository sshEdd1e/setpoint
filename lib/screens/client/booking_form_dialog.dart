import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/repositories.dart';
import '../../models/court.dart';
import '../../services/booking_service.dart';

/// Formulário de agendamento: nome completo e telefone (sem login).
/// Retorna a reserva criada ao fechar, ou `null` se o cliente desistir.
class BookingFormDialog extends StatefulWidget {
  const BookingFormDialog({
    super.key,
    required this.service,
    required this.court,
    required this.date,
    required this.hour,
  });

  final BookingService service;
  final Court court;
  final String date;
  final int hour;

  @override
  State<BookingFormDialog> createState() => _BookingFormDialogState();
}

class _BookingFormDialogState extends State<BookingFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final booking = await widget.service.book(
        court: widget.court,
        date: widget.date,
        hour: widget.hour,
        clientName: _name.text,
        clientPhone: _phone.text,
      );
      if (mounted) Navigator.of(context).pop(booking);
    } on BookingException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Não foi possível concluir a reserva: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('Confirmar reserva'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.court.name}\n'
                '${formatDateLong(widget.date)} • ${formatSlot(widget.hour)}\n'
                'Valor: ${formatMoney(widget.court.pricePerHour)}',
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('booking-name'),
                controller: _name,
                decoration: fieldDecoration('Nome completo', icon: Icons.person),
                textCapitalization: TextCapitalization.words,
                validator: validateFullName,
                enabled: !_saving,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('booking-phone'),
                controller: _phone,
                decoration: fieldDecoration(
                  'Telefone (com DDD)',
                  hint: '(31) 99999-0000',
                  icon: Icons.phone,
                ),
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9()\s-]')),
                  LengthLimitingTextInputFormatter(16),
                ],
                validator: validatePhone,
                enabled: !_saving,
                onFieldSubmitted: (_) => _submit(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: TextStyle(color: scheme.error)),
              ],
              const SizedBox(height: 8),
              Text(
                'Seus dados serão usados apenas para contato sobre a reserva.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('booking-confirm'),
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Confirmar Reserva'),
        ),
      ],
    );
  }
}
