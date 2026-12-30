import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models/booking.dart';
import '../../models/trip.dart';
import '../../widgets/role_app_bar.dart';

class TicketScreen extends StatelessWidget {
  final Booking booking;
  final Trip trip;

  const TicketScreen({super.key, required this.booking, required this.trip});

  String get _qrPayload => jsonEncode({
    'bookingId': booking.id,
    'tripId': booking.tripId,
    'userId': booking.userId,
    'seats': booking.seatNumbers,
    'createdAt': booking.createdAt.toIso8601String(),
  });

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context).formatMediumDate(trip.date);

    return Scaffold(
      appBar: const RoleAppBar(title: 'تذكرة البراق'),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(20),
              child: Column(
                children: [
                  Text(
                    '${trip.fromCity} ← ${trip.toCity}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text('$date • ${trip.time}'),
                  const SizedBox(height: 8),
                  Text('اسم الراكب: ${booking.passengerName}'),
                  Text('المقاعد: ${booking.seatNumbers.join('، ')}'),
                  Text(
                    'الإجمالي: ${booking.totalPrice.toStringAsFixed(0)} ر.س',
                  ),
                  Text('قناة الحجز: ${booking.channel.arabicLabel}'),
                  const SizedBox(height: 20),
                  QrImageView(
                    data: _qrPayload,
                    version: QrVersions.auto,
                    size: 220,
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    'رقم الحجز: ${booking.id}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
