import 'package:flutter/material.dart';

import '../core/routes.dart';
import 'feedback.dart';
import 'page_body.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SetPoint')),
      body: PageBody(
        child: Column(
          children: [
            const EmptyState(
              icon: Icons.construction,
              message: 'Página não encontrada ou ainda em construção.',
            ),
            FilledButton(
              onPressed: () => Navigator.of(context)
                  .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false),
              child: const Text('Voltar ao início'),
            ),
          ],
        ),
      ),
    );
  }
}
