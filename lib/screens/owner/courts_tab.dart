import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../data/repositories.dart';
import '../../models/court.dart';
import '../../services/booking_service.dart';
import '../../widgets/feedback.dart';
import '../../widgets/page_body.dart';
import 'court_form_dialog.dart';

/// Cadastro e gerenciamento das quadras (histórias 2 e 3).
class CourtsTab extends StatefulWidget {
  const CourtsTab({super.key});

  @override
  State<CourtsTab> createState() => _CourtsTabState();
}

class _CourtsTabState extends State<CourtsTab> {
  late Future<List<Court>> _courts;

  BookingService get _service => Provider.of<BookingService>(context, listen: false);

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _courts = _service.allCourts();
  }

  Future<void> _edit([Court? court]) async {
    final result = await showDialog<Court>(
      context: context,
      builder: (_) => CourtFormDialog(court: court),
    );
    if (result == null || !mounted) return;
    await _run(
      () => _service.saveCourt(result),
      court == null ? 'Quadra cadastrada.' : 'Quadra atualizada.',
    );
  }

  Future<void> _toggle(Court court, bool active) => _run(
        () => _service.saveCourt(court.copyWith(active: active)),
        active
            ? '${court.name} disponível para agendamento.'
            : '${court.name} indisponível para novos agendamentos.',
      );

  Future<void> _delete(Court court) async {
    final ok = await confirmDialog(
      context,
      title: 'Excluir quadra?',
      message: 'A quadra "${court.name}" será removida permanentemente.',
      confirmLabel: 'Excluir',
      cancelLabel: 'Cancelar',
    );
    if (!ok || !mounted) return;
    await _run(() => _service.deleteCourt(court), 'Quadra excluída com sucesso.');
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    try {
      await action();
      if (!mounted) return;
      showSnack(context, success);
    } on BookingException catch (e) {
      if (!mounted) return;
      showSnack(context, e.message, error: true);
    } catch (e) {
      if (!mounted) return;
      showSnack(context, 'Erro: $e', error: true);
    }
    if (mounted) setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Quadras',
                        style: Theme.of(context).textTheme.titleLarge),
                  ),
                  FilledButton.icon(
                    key: const Key('court-new'),
                    onPressed: () => _edit(),
                    icon: const Icon(Icons.add),
                    label: const Text('Nova quadra'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FutureBuilder<List<Court>>(
                future: _courts,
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
                  final courts = snapshot.data ?? [];
                  if (courts.isEmpty) {
                    return const EmptyState(
                      icon: Icons.sports_tennis,
                      message: 'Nenhuma quadra cadastrada.',
                    );
                  }
                  return Column(
                    children: [
                      for (final c in courts)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(c.name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium),
                                      Text(
                                        '${c.surface} • '
                                        '${formatMoney(c.pricePerHour)}/hora • '
                                        '${formatHour(c.openHour)}–'
                                        '${formatHour(c.closeHour)}',
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    Switch(
                                      value: c.active,
                                      onChanged: (v) => _toggle(c, v),
                                    ),
                                    Text(c.active ? 'Disponível' : 'Indisponível',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall),
                                  ],
                                ),
                                IconButton(
                                  tooltip: 'Editar',
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => _edit(c),
                                ),
                                IconButton(
                                  tooltip: 'Excluir',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _delete(c),
                                ),
                              ],
                            ),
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
