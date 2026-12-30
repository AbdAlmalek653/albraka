import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_navigation.dart';
import '../../models/trip.dart';
import '../../services/app_state.dart';
import '../../widgets/role_app_bar.dart';
import '../booking/seat_selection_screen.dart';
import 'trip_search_screen.dart';

class TripResultsScreen extends StatelessWidget {
  final TripSearchRequest request;

  const TripResultsScreen({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final trips = appState.searchTrips(
      fromCity: request.fromCity,
      toCity: request.toCity,
      date: request.travelDate,
    );

    return Scaffold(
      appBar: const RoleAppBar(title: 'الرحلات المتاحة'),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${request.fromCity} ← ${request.toCity}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    MaterialLocalizations.of(context)
                        .formatMediumDate(request.travelDate),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('تعديل البحث'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (trips.isEmpty)
            _NoTripsState(fromCity: request.fromCity, toCity: request.toCity)
          else
            for (final trip in trips) ...[
              _TripOptionCard(
                trip: trip,
                onChoose: () =>
                    pushScreen(context, SeatSelectionScreen(trip: trip)),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _NoTripsState extends StatelessWidget {
  final String fromCity;
  final String toCity;

  const _NoTripsState({required this.fromCity, required this.toCity});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 40),
      child: Column(
        children: [
          const Icon(Icons.directions_bus_outlined, size: 48),
          const SizedBox(height: 12),
          Text('لا توجد رحلات من $fromCity إلى $toCity في هذا التاريخ.'),
        ],
      ),
    );
  }
}

class _TripOptionCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback onChoose;

  const _TripOptionCard({required this.trip, required this.onChoose});

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final time = localizations.formatTimeOfDay(
      TimeOfDay(
        hour: int.parse(trip.time.split(':')[0]),
        minute: int.parse(trip.time.split(':')[1]),
      ),
    );
    final availableSeats = trip.totalSeats - trip.bookedSeats.length;

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    time,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(
                  '${trip.price.toStringAsFixed(0)} ر.س',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('${trip.fromCity} ← ${trip.toCity}'),
            const SizedBox(height: 4),
            Text(
              '${trip.busType} • المقاعد المتاحة: $availableSeats • ${trip.status.arabicLabel}',
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: availableSeats == 0 ? null : onChoose,
              child: const Text('اختيار المقاعد'),
            ),
          ],
        ),
      ),
    );
  }
}
