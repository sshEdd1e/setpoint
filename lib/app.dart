import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme.dart';
import 'widgets/page_body.dart';

class SetPointApp extends StatelessWidget {
  const SetPointApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SetPoint',
      debugShowCheckedModeBanner: false,
      theme: buildSetPointTheme(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const _WelcomeScreen(),
    );
  }
}

/// Tela provisória enquanto as funcionalidades são desenvolvidas.
class _WelcomeScreen extends StatelessWidget {
  const _WelcomeScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SetPoint')),
      body: PageBody(
        child: Column(
          children: [
            const SizedBox(height: 48),
            const Icon(Icons.sports_tennis, size: 72, color: kSetPointGreen),
            const SizedBox(height: 16),
            Text('SetPoint', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text('Agendamento de quadras de tênis — em construção.'),
          ],
        ),
      ),
    );
  }
}
