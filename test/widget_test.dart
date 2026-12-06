import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setpoint/app.dart';
import 'package:setpoint/data/backend.dart';
import 'package:setpoint/data/local/local_backend.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final local = LocalBackend(await SharedPreferences.getInstance());
    await local.ensureSeeded(withBookings: false);
    final backend =
        Backend(courts: local, bookings: local, auth: local, isDemo: true);

    await tester.pumpWidget(SetPointApp(
      backend: backend,
      clock: () => DateTime(2026, 12, 4, 7),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('tela inicial lista apenas quadras disponíveis', (tester) async {
    await pumpApp(tester);
    expect(find.text('Agende sua quadra'), findsOneWidget);
    expect(find.text('Quadra 1 – Saibro'), findsOneWidget);
    expect(find.text('Quadra 3 – Beach Tennis'), findsOneWidget);
    // A quadra 4 está desativada (não disponibilizada).
    expect(find.text('Quadra 4 – Saibro coberta'), findsNothing);
  });

  testWidgets('cliente reserva um horário sem login', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Ver horários').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('08:00'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('booking-name')), 'Ana Souza');
    await tester.enterText(
        find.byKey(const Key('booking-phone')), '(31) 99999-0000');
    await tester.tap(find.byKey(const Key('booking-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Reserva confirmada!'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('08:00 · Ocupado'), findsOneWidget);
  });

  testWidgets('login do proprietário com senha errada mostra aviso',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Proprietário'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const Key('login-email')), 'admin@setpoint.app');
    await tester.enterText(find.byKey(const Key('login-password')), 'errada');
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('E-mail ou senha incorretos'), findsOneWidget);
  });
}
