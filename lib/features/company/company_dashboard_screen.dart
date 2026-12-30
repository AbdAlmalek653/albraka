import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../models/app_user.dart';
import '../../models/booking.dart';
import '../../models/trip.dart';
import '../../services/app_state.dart';
import '../../widgets/role_app_bar.dart';
import '../booking/ticket_screen.dart';

class CompanyDashboardScreen extends StatelessWidget {
  const CompanyDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final trips = appState.companyTrips;
    final bookingCount = appState.companyBookings.length;

    return Scaffold(
      appBar: const RoleAppBar(title: 'إدارة الشركة'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push<void>(
          context,
          MaterialPageRoute<void>(builder: (_) => const AddTripScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('إضافة رحلة'),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 88),
        children: [
          Card(
            color: Theme.of(context).colorScheme.secondary,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Row(
                children: [
                  const Icon(Icons.directions_bus_outlined, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'الرحلات: ${trips.length} • الحجوزات: $bookingCount',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const CompanyBookingsScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.confirmation_number_outlined),
                  label: const Text('إدارة الحجوزات'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('الرحلات', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (trips.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsetsDirectional.all(16),
                child: Text('لم تتم إضافة رحلات بعد.'),
              ),
            )
          else
            for (final trip in trips)
              _CompanyTripCard(
                trip: trip,
                onAssignDriver: () => _assignDriver(context, trip),
                onOfficeBooking: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => OfficeBookingScreen(trip: trip),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _assignDriver(BuildContext context, Trip trip) async {
    final appState = context.read<AppState>();
    final drivers = appState.companyDrivers;
    if (drivers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أنشئ حساب سائق قبل تعيينه للرحلة.')),
      );
      return;
    }

    final selectedDriver = await showModalBottomSheet<AppUser>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('اختر السائق')),
            for (final driver in drivers)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(driver.name),
                subtitle: Text(driver.phone),
                onTap: () => Navigator.pop(context, driver),
              ),
          ],
        ),
      ),
    );
    if (selectedDriver == null || !context.mounted) return;

    try {
      appState.assignDriver(tripId: trip.id, driverId: selectedDriver.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تعيين ${selectedDriver.name}')),
      );
    } on AppStateException catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }
}

class _CompanyTripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback onAssignDriver;
  final VoidCallback onOfficeBooking;

  const _CompanyTripCard({
    required this.trip,
    required this.onAssignDriver,
    required this.onOfficeBooking,
  });

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final driver = appState.companyDrivers
        .where((user) => user.id == trip.driverId)
        .firstOrNull;
    final bookings = appState.companyBookings
        .where((booking) => booking.tripId == trip.id)
        .length;

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${trip.fromCity} ← ${trip.toCity}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${MaterialLocalizations.of(context).formatMediumDate(trip.date)}'
              ' • ${trip.time} • ${trip.status.arabicLabel}',
            ),
            Text(
              'السائق: ${driver?.name ?? 'غير معيّن'}'
              ' • الحجوزات: $bookings/${trip.totalSeats}',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                OutlinedButton.icon(
                  onPressed: onAssignDriver,
                  icon: const Icon(Icons.drive_eta_outlined),
                  label: const Text('تعيين سائق'),
                ),
                FilledButton.tonalIcon(
                  onPressed: trip.status == TripStatus.scheduled
                      ? onOfficeBooking
                      : null,
                  icon: const Icon(Icons.point_of_sale_outlined),
                  label: const Text('حجز مكتبي'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AddTripScreen extends StatefulWidget {
  const AddTripScreen({super.key});

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  final _seatsController = TextEditingController(text: '32');
  String _fromCity = albrakCities.first;
  String _toCity = albrakCities[1];
  String _busType = 'VIP';
  DateTime _date = DateUtils.dateOnly(
    DateTime.now().add(const Duration(days: 1)),
  );
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);

  @override
  void dispose() {
    _priceController.dispose();
    _seatsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final pickedDate = await showDatePicker(
      context: context,
      locale: const Locale('ar'),
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (pickedDate != null && mounted) setState(() => _date = pickedDate);
  }

  Future<void> _pickTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (pickedTime != null && mounted) setState(() => _time = pickedTime);
  }

  void _saveTrip() {
    if (!_formKey.currentState!.validate()) return;
    final price = double.tryParse(_priceController.text.trim());
    final seats = int.tryParse(_seatsController.text.trim());
    if (price == null || seats == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تحقق من السعر وعدد المقاعد.')),
      );
      return;
    }

    final time =
        '${_time.hour.toString().padLeft(2, '0')}:'
        '${_time.minute.toString().padLeft(2, '0')}';
    try {
      context.read<AppState>().addTrip(
        fromCity: _fromCity,
        toCity: _toCity,
        date: _date,
        time: time,
        price: price,
        busType: _busType,
        totalSeats: seats,
      );
      Navigator.pop(context);
    } on AppStateException catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RoleAppBar(title: 'إضافة رحلة'),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _fromCity,
              decoration: const InputDecoration(
                labelText: 'مدينة الانطلاق',
                border: OutlineInputBorder(),
              ),
              items: albrakCities
                  .map(
                    (city) => DropdownMenuItem(value: city, child: Text(city)),
                  )
                  .toList(),
              onChanged: (city) {
                if (city != null) setState(() => _fromCity = city);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _toCity,
              decoration: const InputDecoration(
                labelText: 'مدينة الوصول',
                border: OutlineInputBorder(),
              ),
              items: albrakCities
                  .map(
                    (city) => DropdownMenuItem(value: city, child: Text(city)),
                  )
                  .toList(),
              onChanged: (city) {
                if (city != null) setState(() => _toCity = city);
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('تاريخ الرحلة'),
              subtitle: Text(
                MaterialLocalizations.of(context).formatMediumDate(_date),
              ),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickDate,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('وقت الانطلاق'),
              subtitle: Text(_time.format(context)),
              trailing: const Icon(Icons.access_time),
              onTap: _pickTime,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'السعر',
                suffixText: 'ر.س',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'أدخل سعر الرحلة'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _seatsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'عدد المقاعد',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final number = int.tryParse(value ?? '');
                return number == null || number < 1
                    ? 'أدخل عدد مقاعد صالحاً'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _busType,
              decoration: const InputDecoration(
                labelText: 'نوع الحافلة',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'VIP', child: Text('VIP')),
                DropdownMenuItem(value: 'اقتصادي', child: Text('اقتصادي')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _busType = value);
              },
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _saveTrip, child: const Text('حفظ الرحلة')),
          ],
        ),
      ),
    );
  }
}

class OfficeBookingScreen extends StatefulWidget {
  final Trip trip;

  const OfficeBookingScreen({super.key, required this.trip});

  @override
  State<OfficeBookingScreen> createState() => _OfficeBookingScreenState();
}

class _OfficeBookingScreenState extends State<OfficeBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _seatsController = TextEditingController();
  String? _passengerId;

  @override
  void dispose() {
    _seatsController.dispose();
    super.dispose();
  }

  List<int>? _parseSeatNumbers() {
    final parts = _seatsController.text
        .split(RegExp(r'[,،\s]+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return null;
    final seats = parts.map(int.tryParse).toList();
    if (seats.any((seat) => seat == null)) return null;
    return seats.cast<int>();
  }

  void _createOfficeBooking() {
    if (!_formKey.currentState!.validate()) return;
    final seatNumbers = _parseSeatNumbers();
    if (seatNumbers == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل أرقام المقاعد مفصولة بفواصل.')),
      );
      return;
    }

    try {
      final appState = context.read<AppState>();
      final booking = appState.createBooking(
        tripId: widget.trip.id,
        seatNumbers: seatNumbers,
        channel: BookingChannel.office,
        passengerId: _passengerId,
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final passengers = context.watch<AppState>().companyPassengers;
    _passengerId ??= passengers.firstOrNull?.id;

    return Scaffold(
      appBar: const RoleAppBar(title: 'حجز من المكتب'),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(16),
          children: [
            Text(
              '${widget.trip.fromCity} ← ${widget.trip.toCity}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              '${MaterialLocalizations.of(context).formatMediumDate(widget.trip.date)}'
              ' • ${widget.trip.time} • ${widget.trip.price} ر.س للمقعد',
            ),
            const SizedBox(height: 16),
            if (passengers.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsetsDirectional.all(16),
                  child: Text('أنشئ حساب زبون قبل تسجيل حجز مكتبي.'),
                ),
              )
            else ...[
              DropdownButtonFormField<String>(
                initialValue: _passengerId,
                decoration: const InputDecoration(
                  labelText: 'الزبون',
                  border: OutlineInputBorder(),
                ),
                items: passengers
                    .map(
                      (passenger) => DropdownMenuItem(
                        value: passenger.id,
                        child: Text('${passenger.name} • ${passenger.phone}'),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _passengerId = value),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _seatsController,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  labelText: 'أرقام المقاعد',
                  hintText: 'مثال: 4, 5',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'أدخل مقعداً واحداً على الأقل'
                    : null,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _createOfficeBooking,
                icon: const Icon(Icons.point_of_sale_outlined),
                label: const Text('تأكيد الحجز النقدي'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class CompanyBookingsScreen extends StatelessWidget {
  const CompanyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final bookings = appState.companyBookings.reversed.toList();

    return Scaffold(
      appBar: const RoleAppBar(title: 'إدارة الحجوزات'),
      body: bookings.isEmpty
          ? const Center(child: Text('لا توجد حجوزات مسجلة بعد.'))
          : ListView.separated(
              padding: const EdgeInsetsDirectional.all(16),
              itemCount: bookings.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final booking = bookings[index];
                final trip = appState.tripById(booking.tripId);
                final passenger = appState.companyPassengers
                    .where((user) => user.id == booking.userId)
                    .firstOrNull;

                return Card(
                  child: ListTile(
                    title: Text(passenger?.name ?? booking.passengerName),
                    subtitle: Text(
                      '${trip?.fromCity ?? ''} ← ${trip?.toCity ?? ''}'
                      ' • ${booking.channel.arabicLabel}'
                      ' • المقاعد ${booking.seatNumbers.join('، ')}',
                    ),
                    trailing: Icon(
                      booking.isCheckedIn
                          ? Icons.check_circle
                          : Icons.event_seat,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
