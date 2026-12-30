import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking.dart';
import '../../models/trip.dart';
import '../../services/app_state.dart';
import '../../widgets/role_app_bar.dart';

class DriverDashboardScreen extends StatelessWidget {
  const DriverDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trips = context.watch<AppState>().tripsForCurrentDriver();

    return Scaffold(
      appBar: const RoleAppBar(title: 'رحلاتي كسائق'),
      body: trips.isEmpty
          ? const Center(child: Text('لا توجد رحلات مسندة إليك حالياً.'))
          : ListView.separated(
              padding: const EdgeInsetsDirectional.all(16),
              itemCount: trips.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final trip = trips[index];
                return _DriverTripCard(
                  trip: trip,
                  onTap: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => DriverTripDetailsScreen(tripId: trip.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _DriverTripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback onTap;

  const _DriverTripCard({required this.trip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text('${trip.fromCity} ← ${trip.toCity}'),
        subtitle: Text(
          '${MaterialLocalizations.of(context).formatMediumDate(trip.date)}'
          ' • ${trip.time} • ${trip.status.arabicLabel}',
        ),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      ),
    );
  }
}

class DriverTripDetailsScreen extends StatelessWidget {
  final String tripId;

  const DriverTripDetailsScreen({super.key, required this.tripId});

  void _updateStatus(BuildContext context, TripStatus status) {
    try {
      context.read<AppState>().updateTripStatus(tripId: tripId, status: status);
    } on AppStateException catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final trip = appState.tripById(tripId);
    if (trip == null) {
      return const Scaffold(body: Center(child: Text('الرحلة غير موجودة.')));
    }

    final bookings = appState.bookingsForTrip(tripId);
    final nextStatus = switch (trip.status) {
      TripStatus.scheduled => TripStatus.boarding,
      TripStatus.boarding => TripStatus.inProgress,
      TripStatus.inProgress => TripStatus.completed,
      TripStatus.completed || TripStatus.cancelled => null,
    };
    final statusAction = switch (nextStatus) {
      TripStatus.boarding => 'بدء صعود الركاب',
      TripStatus.inProgress => 'بدء الرحلة',
      TripStatus.completed => 'إنهاء الرحلة',
      TripStatus.scheduled || TripStatus.cancelled || null => null,
    };

    return Scaffold(
      appBar: RoleAppBar(title: 'كشف ركاب ${trip.fromCity} - ${trip.toCity}'),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('حالة الرحلة: ${trip.status.arabicLabel}'),
                  const SizedBox(height: 8),
                  Text('الحافلة: ${trip.busType} • ${trip.time}'),
                  if (statusAction != null && nextStatus != null) ...[
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => _updateStatus(context, nextStatus),
                      child: Text(statusAction),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'الركاب (${bookings.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (bookings.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsetsDirectional.all(16),
                child: Text('لا توجد حجوزات على هذه الرحلة بعد.'),
              ),
            )
          else
            for (final booking in bookings)
              _PassengerBookingCard(booking: booking),
        ],
      ),
    );
  }
}

class _PassengerBookingCard extends StatelessWidget {
  final Booking booking;

  const _PassengerBookingCard({required this.booking});

  void _checkIn(BuildContext context) {
    try {
      context.read<AppState>().checkInTicket(booking.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تأكيد صعود ${booking.passengerName}')),
      );
    } on AppStateException catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              booking.passengerName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'المقاعد: ${booking.seatNumbers.join('، ')}'
              ' • الحجز عبر ${booking.channel.arabicLabel}',
            ),
            const SizedBox(height: 8),
            booking.isCheckedIn
                ? const Chip(
                    avatar: Icon(Icons.check_circle_outline),
                    label: Text('تم تأكيد الصعود'),
                  )
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      onPressed: () => _checkIn(context),
                      icon: const Icon(Icons.how_to_reg),
                      label: const Text('تأكيد صعود الراكب'),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
