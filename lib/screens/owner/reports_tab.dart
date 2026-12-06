import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../models/court.dart';
import '../../services/booking_service.dart';
import '../../services/report_service.dart';
import '../../widgets/feedback.dart';
import '../../widgets/page_body.dart';

/// Relatório de locações por período, identificando os clientes.
class ReportsTab extends StatefulWidget {
  const ReportsTab({super.key});

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  late DateTime _start;
  late DateTime _end;
  String? _courtId;
  bool _includeCancelled = false;
  List<Court> _courts = [];
  Future<RentalReport>? _report;

  BookingService get _service => Provider.of<BookingService>(context, listen: false);

  @override
  void initState() {
    super.initState();
    final now = _service.now();
    _start = DateTime(now.year, now.month, 1);
    _end = DateTime(now.year, now.month, now.day);
    _service.allCourts().then((c) {
      if (mounted) setState(() => _courts = c);
    });
    _report = _buildReport();
  }

  Future<RentalReport> _buildReport() {
    final start = dateKey(_start);
    final end = dateKey(_end);
    final courtId = _courtId;
    final includeCancelled = _includeCancelled;
    return _service.bookingsInPeriod(start, end).then(
          (list) => RentalReport.build(
            startDate: start,
            endDate: end,
            bookings: list,
            courtId: courtId,
            includeCancelled: includeCancelled,
          ),
        );
  }

  void _generate() {
    setState(() {
      _report = _buildReport();
    });
  }

  Future<void> _pickPeriod() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      initialDateRange: DateTimeRange(start: _start, end: _end),
    );
    if (range == null) return;
    _start = range.start;
    _end = range.end;
    _generate();
  }

  Future<void> _copyCsv(RentalReport report) async {
    await Clipboard.setData(ClipboardData(text: report.toCsv()));
    if (mounted) {
      showSnack(context, 'CSV copiado. Cole em uma planilha (Excel/Sheets).');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      children: [
        PageBody(
          maxWidth: 1100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Relatório de locações', style: text.titleLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickPeriod,
                    icon: const Icon(Icons.date_range),
                    label: Text(
                      'Período: ${formatDateBr(dateKey(_start))} a '
                      '${formatDateBr(dateKey(_end))}',
                    ),
                  ),
                  DropdownButton<String?>(
                    value: _courtId,
                    hint: const Text('Todas as quadras'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Todas as quadras'),
                      ),
                      for (final c in _courts)
                        DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
                    ],
                    onChanged: (v) {
                      _courtId = v;
                      _generate();
                    },
                  ),
                  FilterChip(
                    label: const Text('Incluir cancelados'),
                    selected: _includeCancelled,
                    onSelected: (v) {
                      _includeCancelled = v;
                      _generate();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FutureBuilder<RentalReport>(
                future: _report,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LoadingState();
                  }
                  if (snapshot.hasError) {
                    return ErrorState(error: snapshot.error, onRetry: _generate);
                  }
                  final report = snapshot.data!;
                  if (report.bookings.isEmpty) {
                    return const EmptyState(
                      icon: Icons.query_stats,
                      message: 'Nenhuma locação no período selecionado.',
                    );
                  }
                  return _ReportView(
                    report: report,
                    onCopyCsv: () => _copyCsv(report),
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

class _ReportView extends StatelessWidget {
  const _ReportView({required this.report, required this.onCopyCsv});

  final RentalReport report;
  final VoidCallback onCopyCsv;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _StatCard(label: 'Locações', value: '${report.totalRentals}'),
            _StatCard(label: 'Receita estimada', value: formatMoney(report.revenue)),
            _StatCard(label: 'Clientes', value: '${report.clients.length}'),
            _StatCard(label: 'Cancelamentos', value: '${report.cancelledCount}'),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: Text('Clientes no período', style: text.titleMedium)),
            OutlinedButton.icon(
              onPressed: onCopyCsv,
              icon: const Icon(Icons.copy),
              label: const Text('Copiar CSV'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Cliente')),
              DataColumn(label: Text('Telefone')),
              DataColumn(label: Text('Locações'), numeric: true),
              DataColumn(label: Text('Total'), numeric: true),
            ],
            rows: [
              for (final c in report.clients)
                DataRow(cells: [
                  DataCell(Text(c.name)),
                  DataCell(Text(formatPhone(c.phone))),
                  DataCell(Text('${c.count}')),
                  DataCell(Text(formatMoney(c.total))),
                ]),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Locações detalhadas', style: text.titleMedium),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Data')),
              DataColumn(label: Text('Horário')),
              DataColumn(label: Text('Quadra')),
              DataColumn(label: Text('Cliente')),
              DataColumn(label: Text('Telefone')),
              DataColumn(label: Text('Valor'), numeric: true),
              DataColumn(label: Text('Situação')),
            ],
            rows: [
              for (final b in report.bookings)
                DataRow(cells: [
                  DataCell(Text(formatDateBr(b.date))),
                  DataCell(Text(formatSlot(b.hour))),
                  DataCell(Text(b.courtName)),
                  DataCell(Text(b.clientName)),
                  DataCell(Text(formatPhone(b.clientPhone))),
                  DataCell(Text(formatMoney(b.price))),
                  DataCell(Text(b.isActive ? 'Ativa' : 'Cancelada')),
                ]),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 200,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: text.bodyMedium),
              const SizedBox(height: 4),
              Text(value, style: text.headlineSmall),
            ],
          ),
        ),
      ),
    );
  }
}
