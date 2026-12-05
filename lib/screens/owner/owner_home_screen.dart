import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../data/backend.dart';
import '../../widgets/feedback.dart';
import 'courts_tab.dart';

/// Painel do proprietário: quadras, agendamentos e relatórios.
/// Só é exibido para quem fez login como proprietário.
class OwnerHomeScreen extends StatefulWidget {
  const OwnerHomeScreen({super.key});

  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  late final Future<bool> _signedIn;

  @override
  void initState() {
    super.initState();
    _signedIn = Provider.of<Backend>(context, listen: false).auth.isOwnerSignedIn();
  }

  Future<void> _logout() async {
    await Provider.of<Backend>(context, listen: false).auth.signOutOwner();
    if (!mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _signedIn,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: LoadingState());
        }
        if (snapshot.data != true) {
          // Acesso negado: volta para o login.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              Navigator.of(context).pushReplacementNamed(AppRoutes.ownerLogin);
            }
          });
          return const Scaffold(body: LoadingState());
        }
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('SetPoint • Proprietário'),
              actions: [
                if (Provider.of<Backend>(context, listen: false).isDemo) const DemoBanner(),
                IconButton(
                  tooltip: 'Sair',
                  icon: const Icon(Icons.logout),
                  onPressed: _logout,
                ),
              ],
              bottom: const TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.sports_tennis), text: 'Quadras'),
                  Tab(icon: Icon(Icons.event_note), text: 'Agendamentos'),
                  Tab(icon: Icon(Icons.query_stats), text: 'Relatórios'),
                ],
              ),
            ),
            body: const TabBarView(
              children: [
                CourtsTab(),
                EmptyState(
                  icon: Icons.construction,
                  message: 'Consulta de agendamentos em desenvolvimento.',
                ),
                EmptyState(
                  icon: Icons.construction,
                  message: 'Relatórios em desenvolvimento.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
