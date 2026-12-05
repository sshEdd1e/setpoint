import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../models/court.dart';

/// Cadastro/edição de quadra. Retorna a quadra preenchida (sem salvar).
class CourtFormDialog extends StatefulWidget {
  const CourtFormDialog({super.key, this.court});

  /// `null` para cadastrar uma nova quadra.
  final Court? court;

  @override
  State<CourtFormDialog> createState() => _CourtFormDialogState();
}

class _CourtFormDialogState extends State<CourtFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _price;
  late String _surface;
  late int _openHour;
  late int _closeHour;
  late bool _active;
  String? _error;

  @override
  void initState() {
    super.initState();
    final c = widget.court;
    _name = TextEditingController(text: c?.name ?? '');
    _description = TextEditingController(text: c?.description ?? '');
    _price = TextEditingController(
      text: c == null ? '' : c.pricePerHour.toStringAsFixed(2).replaceAll('.', ','),
    );
    _surface = c?.surface ?? Court.surfaces.first;
    if (!Court.surfaces.contains(_surface)) _surface = Court.surfaces.first;
    _openHour = c?.openHour ?? 6;
    _closeHour = c?.closeHour ?? 23;
    _active = c?.active ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    final valid = _formKey.currentState!.validate();
    if (!valid) {
      setState(() => _error = 'Preencha todos os campos obrigatórios');
      return;
    }
    if (_closeHour <= _openHour) {
      setState(() => _error = 'O fechamento deve ser depois da abertura.');
      return;
    }
    final price = double.parse(_price.text.trim().replaceAll(',', '.'));
    final court = Court(
      id: widget.court?.id ?? '',
      name: normalizeName(_name.text),
      surface: _surface,
      description: _description.text.trim(),
      pricePerHour: price,
      openHour: _openHour,
      closeHour: _closeHour,
      active: _active,
    );
    Navigator.of(context).pop(court);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.court == null ? 'Nova quadra' : 'Editar quadra'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('court-name'),
                  controller: _name,
                  decoration: fieldDecoration('Nome da quadra *'),
                  validator: validateRequired,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: _surface,
                  decoration: fieldDecoration('Tipo de piso *'),
                  items: [
                    for (final s in Court.surfaces)
                      DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: (v) => setState(() => _surface = v ?? _surface),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('court-price'),
                  controller: _price,
                  decoration: fieldDecoration('Valor por hora (R\$) *'),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: validatePrice,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _HourDropdown(
                        label: 'Abre às',
                        value: _openHour,
                        hours: [for (var h = 0; h <= 23; h++) h],
                        onChanged: (h) => setState(() => _openHour = h),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _HourDropdown(
                        label: 'Fecha às',
                        value: _closeHour,
                        hours: [for (var h = 1; h <= 24; h++) h],
                        onChanged: (h) => setState(() => _closeHour = h),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  decoration: fieldDecoration('Descrição (opcional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 4),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Disponível para agendamento'),
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                ),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('court-save'),
          onPressed: _save,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _HourDropdown extends StatelessWidget {
  const _HourDropdown({
    required this.label,
    required this.value,
    required this.hours,
    required this.onChanged,
  });

  final String label;
  final int value;
  final List<int> hours;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      // ignore: deprecated_member_use
      value: value,
      decoration: fieldDecoration(label),
      items: [
        for (final h in hours)
          DropdownMenuItem(value: h, child: Text(formatHour(h))),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
