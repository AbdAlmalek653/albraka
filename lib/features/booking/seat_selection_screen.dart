import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking.dart';
import '../../models/trip.dart';
import '../../services/app_state.dart';
import '../../widgets/role_app_bar.dart';
import 'ticket_screen.dart';

class SeatSelectionScreen extends StatefulWidget {
  final Trip trip;
  final BookingChannel channel;
  final String? passengerId;

  const SeatSelectionScreen({
    super.key,
    required this.trip,
    this.channel = BookingChannel.app,
    this.passengerId,
  });

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final Set<int> _selectedSeats = {};
  bool _isBooking = false;

  void _confirmBooking() {
    if (_selectedSeats.isEmpty || _isBooking) return;
    setState(() => _isBooking = true);

    try {
      final appState = context.read<AppState>();
      final booking = appState.createBooking(
        tripId: widget.trip.id,
        seatNumbers: _selectedSeats.toList(),
        channel: widget.channel,
        passengerId: widget.passengerId,
      );
      final trip = appState.tripById(widget.trip.id);
      if (trip == null) {
        throw const AppStateException('تعذر العثور على الرحلة بعد الحجز.');
      }

      Navigator.pushReplacement<void, void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => TicketScreen(booking: booking, trip: trip),
        ),
      );
    } on AppStateException catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
      setState(() => _isBooking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentTrip =
        context.watch<AppState>().tripById(widget.trip.id) ?? widget.trip;
    final totalPrice = _selectedSeats.length * currentTrip.price;

    return Scaffold(
      appBar: RoleAppBar(
        title: '${currentTrip.fromCity} ← ${currentTrip.toCity}',
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const _LegendItem(
                  color: Colors.white,
                  border: Colors.teal,
                  label: 'متاح',
                ),
                const _LegendItem(color: Colors.teal, label: 'مختار'),
                _LegendItem(color: Colors.grey.shade400, label: 'محجوز'),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsetsDirectional.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: currentTrip.totalSeats,
              itemBuilder: (context, index) {
                final seatNumber = index + 1;
                final isBooked = currentTrip.bookedSeats.contains(seatNumber);
                final isSelected = _selectedSeats.contains(seatNumber);
                final seatColor = isBooked
                    ? Colors.grey.shade400
                    : isSelected
                    ? Colors.teal
                    : Colors.white;

                return InkWell(
                  onTap: isBooked
                      ? null
                      : () {
                          setState(() {
                            if (isSelected) {
                              _selectedSeats.remove(seatNumber);
                            } else {
                              _selectedSeats.add(seatNumber);
                            }
                          });
                        },
                  child: Container(
                    decoration: BoxDecoration(
                      color: seatColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.teal),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$seatNumber',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsetsDirectional.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'المقاعد: ${_selectedSeats.length} | المجموع: ${totalPrice.toStringAsFixed(0)}',
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: _selectedSeats.isEmpty || _isBooking
                      ? null
                      : _confirmBooking,
                  child: Text(
                    widget.channel == BookingChannel.office
                        ? 'تأكيد الحجز المكتبي'
                        : 'تأكيد الحجز',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final Color? border;
  final String label;

  const _LegendItem({required this.color, this.border, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: border ?? color),
          ),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}
