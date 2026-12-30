import 'package:flutter/material.dart';

import '../../core/app_navigation.dart';
import '../booking/my_tickets_screen.dart';
import '../profile/account_screen.dart';
import '../trips/trip_results_screen.dart';
import '../trips/trip_search_screen.dart';

class PassengerHomeScreen extends StatelessWidget {
  const PassengerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TripSearchScreen(
      onSearch: (request) =>
          pushScreen(context, TripResultsScreen(request: request)),
      onHomePressed: () =>
          Navigator.of(context).popUntil((route) => route.isFirst),
      onTicketsPressed: () => pushScreen(context, const MyTicketsScreen()),
      onAccountPressed: () => pushScreen(context, const AccountScreen()),
      onLogout: () => logoutToLogin(context),
    );
  }
}
