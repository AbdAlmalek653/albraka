import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/app_state.dart';
import '../../widgets/role_app_bar.dart';
import 'ticket_screen.dart';

class MyTicketsScreen extends StatelessWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final bookings = appState.currentUserBookings.reversed.toList();

    return Scaffold(
      appBar: const RoleAppBar(title: 'تذاكري'),
      body: bookings.isEmpty
          ? const _EmptyTicketsState()
          : ListView.separated(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 24),
              itemCount: bookings.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final booking = bookings[index];
                final trip = appState.tripById(booking.tripId);
                if (trip == null) {
                  return const Card(
                    child: ListTile(title: Text('تعذر العثور على الرحلة.')),
                  );
                }

                return Card(
                  child: ListTile(
                    title: Text('${trip.fromCity} ← ${trip.toCity}'),
                    subtitle: Text(
                      'المقاعد: ${booking.seatNumbers.join('، ')}'
                      ' • ${booking.totalPrice.toStringAsFixed(0)} ر.س',
                    ),
                    trailing: const Icon(Icons.qr_code_2),
                    onTap: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            TicketScreen(booking: booking, trip: trip),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyTicketsState extends StatelessWidget {
  const _EmptyTicketsState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.confirmation_number_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد تذاكر بعد',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'ابحث عن رحلة واحجز مقعدك لتظهر تذكرتك هنا.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
