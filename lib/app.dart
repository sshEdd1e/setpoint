import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'core/theme.dart';
import 'data/backend.dart';
import 'screens/client/home_screen.dart';
import 'screens/client/my_bookings_screen.dart';
import 'screens/owner/login_screen.dart';
import 'screens/owner/owner_home_screen.dart';
import 'services/booking_service.dart';
import 'widgets/not_found_screen.dart';

class SetPointApp extends StatelessWidget {
  const SetPointApp({super.key, required this.backend, this.clock});

  final Backend backend;

  /// Relógio injetável (usado nos testes).
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<Backend>.value(value: backend),
        Provider<BookingService>(
          create: (_) => BookingService(
            courts: backend.courts,
            bookings: backend.bookings,
            auth: backend.auth,
            clock: clock,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'SetPoint',
        debugShowCheckedModeBanner: false,
        theme: buildSetPointTheme(),
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        initialRoute: AppRoutes.home,
        routes: {
          AppRoutes.home: (_) => const HomeScreen(),
          AppRoutes.myBookings: (_) => const MyBookingsScreen(),
          AppRoutes.ownerLogin: (_) => const OwnerLoginScreen(),
          AppRoutes.owner: (_) => const OwnerHomeScreen(),
        },
        onUnknownRoute: (_) =>
            MaterialPageRoute(builder: (_) => const NotFoundScreen()),
      ),
    );
  }
}
