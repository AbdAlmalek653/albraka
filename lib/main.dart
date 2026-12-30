import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/company/company_dashboard_screen.dart';
import 'features/driver/driver_dashboard_screen.dart';
import 'features/passenger/passenger_home_screen.dart';
import 'models/app_user.dart';
import 'services/app_state.dart';

void main() {
  runApp(const AlBuraqApp());
}

class AlBuraqApp extends StatelessWidget {
  const AlBuraqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'البراق للسفريات',
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light,
        home: const _RoleRouter(),
      ),
    );
  }
}

class _RoleRouter extends StatelessWidget {
  const _RoleRouter();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    if (user == null) return const LoginScreen();

    return switch (user.role) {
      UserRole.passenger => const PassengerHomeScreen(),
      UserRole.driver => const DriverDashboardScreen(),
      UserRole.company => const CompanyDashboardScreen(),
    };
  }
}
