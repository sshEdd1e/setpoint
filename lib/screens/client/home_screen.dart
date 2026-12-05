import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../data/backend.dart';
import '../../models/court.dart';
import '../../services/booking_rules.dart';
import '../../services/booking_service.dart';
import '../../widgets/feedback.dart';
import '../../widgets/page_body.dart';
import 'court_schedule_screen.dart';

/// Tela inicial do cliente: lista as quadras disponíveis (sem login).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Court>> _courts;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _courts = Provider.of<BookingService>(context, listen: false).availableCourts();
  }

  @override
  Widget build(BuildContext context) {
    final isDemo = Provider.of<Backend>(context, listen: false).isDemo;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SetPoint'),
        actions: [
          TextButton.icon(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.myBookings),
            icon: const Icon(Icons.event_note),
            label: const Text('Minhas reservas'),
          ),
          TextButton.icon(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.ownerLogin),
            icon: const Icon(Icons.admin_panel_settings_outlined),
            label: const Text('Proprietário'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(_load);
          await _courts;
        },
        child: ListView(
          children: [
            PageBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Agende sua quadra',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  const Text(
                    'Escolha uma quadra, veja os horários livres e reserve '
                    '1 hora de jogo. Não é preciso criar conta: basta '
                    'informar nome completo e telefone. Limite de '
                    '${BookingRules.maxBookingsPerDay} horários por dia.',
                  ),
                  if (isDemo) ...[
                    const SizedBox(height: 8),
                    const DemoBanner(),
                  ],
                  const SizedBox(height: 16),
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
                          message: 'Nenhuma quadra disponível no momento.',
                        );
                      }
                      return Column(
                        children: [
                          for (final court in courts) _CourtCard(court: court),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourtCard extends StatelessWidget {
  const _CourtCard({required this.court});

  final Court court;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const CircleAvatar(child: Icon(Icons.sports_tennis)),
        title: Text(court.name),
        subtitle: Text(
          '${court.surface} • ${formatMoney(court.pricePerHour)}/hora • '
          '${formatHour(court.openHour)} às ${formatHour(court.closeHour)}'
          '${court.description.isEmpty ? '' : '\n${court.description}'}',
        ),
        isThreeLine: court.description.isNotEmpty,
        trailing: FilledButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CourtScheduleScreen(court: court),
            ),
          ),
          child: const Text('Ver horários'),
        ),
      ),
    );
  }
}
