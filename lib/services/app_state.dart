import 'package:flutter/foundation.dart';

import '../core/app_constants.dart';
import '../models/app_user.dart';
import '../models/booking.dart';
import '../models/trip.dart';

class AppStateException implements Exception {
  final String message;

  const AppStateException(this.message);

  @override
  String toString() => message;
}

class AppState extends ChangeNotifier {
  static const String demoPassword = '123456';

  final Map<String, AppUser> _users = {};
  final Map<String, String> _passwords = {};
  final List<Trip> _trips = [];
  final List<Booking> _bookings = [];
  int _idSequence = 1;
  AppUser? _currentUser;
  late final DateTime sampleTravelDate = _createSampleDate();

  AppState({bool seedDemoData = true}) {
    if (seedDemoData) _seedDemoData();
  }

  AppUser? get currentUser => _currentUser;
  List<Trip> get trips {
    final user = _currentUser;
    if (user == null) return const [];
    if (user.role == UserRole.driver) return tripsForCurrentDriver();
    return List.unmodifiable(_trips);
  }

  List<Trip> get companyTrips {
    if (_currentUser?.role != UserRole.company) return const [];
    return List.unmodifiable(_trips);
  }

  List<Booking> get companyBookings {
    if (_currentUser?.role != UserRole.company) return const [];
    return List.unmodifiable(_bookings);
  }

  List<AppUser> get companyDrivers {
    if (_currentUser?.role != UserRole.company) return const [];
    return List.unmodifiable(
      _users.values.where((user) => user.role == UserRole.driver),
    );
  }

  List<AppUser> get companyPassengers {
    if (_currentUser?.role != UserRole.company) return const [];
    return List.unmodifiable(
      _users.values.where((user) => user.role == UserRole.passenger),
    );
  }

  List<Booking> get currentUserBookings {
    final user = _currentUser;
    if (user == null || user.role != UserRole.passenger) return const [];
    return List.unmodifiable(
      _bookings.where((booking) => booking.userId == user.id),
    );
  }

  DateTime _createSampleDate() {
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);
    final lastAvailableDate = normalizedToday.add(const Duration(days: 180));
    final sampleDate = DateTime(2027, 1, 4);

    if (sampleDate.isBefore(normalizedToday)) return normalizedToday;
    if (sampleDate.isAfter(lastAvailableDate)) {
      return normalizedToday.add(const Duration(days: 7));
    }
    return sampleDate;
  }

  void _seedDemoData() {
    _addDemoUser(
      id: 'user-passenger',
      name: 'أحمد المسافر',
      phone: '0900000001',
      email: 'passenger@albrak.test',
      password: demoPassword,
      role: UserRole.passenger,
    );
    _addDemoUser(
      id: 'user-driver',
      name: 'خالد السائق',
      phone: '0900000002',
      email: 'driver@albrak.test',
      password: demoPassword,
      role: UserRole.driver,
    );
    _addDemoUser(
      id: 'user-company',
      name: 'شركة البراق',
      phone: '0900000003',
      email: 'company@albrak.test',
      password: demoPassword,
      role: UserRole.company,
    );

    _trips.addAll([
      Trip(
        id: 'trip-damascus-aleppo-morning',
        fromCity: 'دمشق',
        toCity: 'حلب',
        date: sampleTravelDate,
        time: '08:00',
        price: 89,
        busType: 'VIP',
        driverId: 'user-driver',
        totalSeats: 32,
        bookedSeats: const [3, 7, 12, 18],
        status: TripStatus.scheduled,
      ),
      Trip(
        id: 'trip-damascus-aleppo-evening',
        fromCity: 'دمشق',
        toCity: 'حلب',
        date: sampleTravelDate,
        time: '14:30',
        price: 75,
        busType: 'اقتصادي',
        driverId: 'user-driver',
        totalSeats: 32,
        bookedSeats: const [2, 5, 9, 21],
        status: TripStatus.scheduled,
      ),
      Trip(
        id: 'trip-aleppo-idlib',
        fromCity: 'حلب',
        toCity: 'إدلب',
        date: sampleTravelDate,
        time: '10:15',
        price: 39,
        busType: 'اقتصادي',
        driverId: null,
        totalSeats: 28,
        bookedSeats: const [],
        status: TripStatus.scheduled,
      ),
    ]);
  }

  void _addDemoUser({
    required String id,
    required String name,
    required String phone,
    required String email,
    required String password,
    required UserRole role,
  }) {
    _users[id] = AppUser(
      id: id,
      name: name,
      phone: phone,
      email: email,
      role: role,
    );
    _passwords[id] = password;
  }

  AppUser login({
    required String identifier,
    required String password,
    required UserRole role,
  }) {
    final normalizedIdentifier = identifier.trim().toLowerCase();
    AppUser? user;
    for (final candidate in _users.values) {
      if (candidate.email.toLowerCase() == normalizedIdentifier ||
          candidate.phone == identifier.trim()) {
        user = candidate;
        break;
      }
    }

    if (user == null || _passwords[user.id] != password) {
      throw const AppStateException('بيانات الدخول غير صحيحة.');
    }
    if (user.role != role) {
      throw AppStateException(
        'هذا الحساب مسجل بصفة ${user.role.arabicLabel}. اختر نوع الحساب الصحيح.',
      );
    }

    _currentUser = user;
    notifyListeners();
    return user;
  }

  AppUser createAccount({
    required String name,
    required String phone,
    required String email,
    required String password,
    required UserRole role,
  }) {
    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty || cleanPhone.isEmpty || cleanEmail.isEmpty) {
      throw const AppStateException('أكمل جميع بيانات الحساب.');
    }
    if (password.length < 6) {
      throw const AppStateException('كلمة المرور يجب ألا تقل عن 6 أحرف.');
    }
    if (_users.values.any(
      (user) =>
          user.email.toLowerCase() == cleanEmail || user.phone == cleanPhone,
    )) {
      throw const AppStateException('رقم الهاتف أو البريد مسجل مسبقاً.');
    }

    final user = AppUser(
      id: _newId('user'),
      name: cleanName,
      phone: cleanPhone,
      email: cleanEmail,
      role: role,
    );
    _users[user.id] = user;
    _passwords[user.id] = password;
    _currentUser = user;
    notifyListeners();
    return user;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  List<Trip> searchTrips({
    required String fromCity,
    required String toCity,
    required DateTime date,
  }) {
    if (_currentUser?.role != UserRole.passenger) return const [];
    final searchDate = DateTime(date.year, date.month, date.day);
    return List.unmodifiable(
      _trips.where(
        (trip) =>
            trip.fromCity == fromCity &&
            trip.toCity == toCity &&
            trip.date.year == searchDate.year &&
            trip.date.month == searchDate.month &&
            trip.date.day == searchDate.day &&
            trip.status != TripStatus.cancelled &&
            trip.status != TripStatus.completed,
      ),
    );
  }

  Trip? tripById(String tripId) {
    final user = _currentUser;
    if (user == null) return null;
    final trip = _findTrip(tripId);
    if (user.role != UserRole.driver || trip?.driverId == user.id) return trip;
    return null;
  }

  List<Trip> tripsForCurrentDriver() {
    final driver = _currentUser;
    if (driver == null || driver.role != UserRole.driver) return const [];
    return List.unmodifiable(
      _trips.where((trip) => trip.driverId == driver.id),
    );
  }

  List<Booking> bookingsForTrip(String tripId) {
    final user = _currentUser;
    if (user == null) return const [];
    final trip = _findTrip(tripId);
    if (trip == null) {
      throw const AppStateException('الرحلة غير موجودة.');
    }
    if (user.role == UserRole.company) {
      return List.unmodifiable(
        _bookings.where((booking) => booking.tripId == tripId),
      );
    }
    if (user.role == UserRole.driver && trip.driverId == user.id) {
      return List.unmodifiable(
        _bookings.where((booking) => booking.tripId == tripId),
      );
    }
    if (user.role == UserRole.passenger) {
      return List.unmodifiable(
        _bookings.where(
          (booking) => booking.tripId == tripId && booking.userId == user.id,
        ),
      );
    }
    throw const AppStateException('لا تملك صلاحية عرض حجوزات هذه الرحلة.');
  }

  Booking createBooking({
    required String tripId,
    required List<int> seatNumbers,
    BookingChannel channel = BookingChannel.app,
    String? passengerId,
  }) {
    final currentUser = _requireUser();
    late final AppUser passenger;

    if (channel == BookingChannel.app) {
      if (currentUser.role != UserRole.passenger) {
        throw const AppStateException(
          'الحجز من التطبيق متاح لحساب الزبون فقط.',
        );
      }
      if (passengerId != null && passengerId != currentUser.id) {
        throw const AppStateException('لا يمكنك إنشاء حجز لحساب زبون آخر.');
      }
      passenger = currentUser;
    } else {
      if (currentUser.role != UserRole.company) {
        throw const AppStateException('الحجز المكتبي متاح لحساب الشركة فقط.');
      }
      if (passengerId == null) {
        throw const AppStateException('اختر حساب الزبون للحجز المكتبي.');
      }
      final selectedPassenger = _users[passengerId];
      if (selectedPassenger == null ||
          selectedPassenger.role != UserRole.passenger) {
        throw const AppStateException('حساب الزبون المحدد غير صالح.');
      }
      passenger = selectedPassenger;
    }

    final trip = _requireTrip(tripId);
    if (trip.status != TripStatus.scheduled &&
        trip.status != TripStatus.boarding) {
      throw const AppStateException('لا يمكن الحجز على هذه الرحلة حالياً.');
    }
    if (seatNumbers.isEmpty) {
      throw const AppStateException('اختر مقعداً واحداً على الأقل.');
    }
    if (seatNumbers.toSet().length != seatNumbers.length) {
      throw const AppStateException('لا يمكن اختيار المقعد نفسه أكثر من مرة.');
    }

    final sortedSeats = List<int>.from(seatNumbers)..sort();
    for (final seat in sortedSeats) {
      if (seat < 1 || seat > trip.totalSeats) {
        throw AppStateException('رقم المقعد $seat غير صالح.');
      }
      if (trip.bookedSeats.contains(seat)) {
        throw AppStateException('المقعد $seat محجوز بالفعل.');
      }
    }

    final booking = Booking(
      id: _newId('booking'),
      tripId: trip.id,
      userId: passenger.id,
      passengerName: passenger.name,
      seatNumbers: List.unmodifiable(sortedSeats),
      totalPrice: trip.price * sortedSeats.length,
      channel: channel,
      isCheckedIn: false,
      createdAt: DateTime.now(),
    );

    final updatedSeats = [...trip.bookedSeats, ...sortedSeats]..sort();
    _replaceTrip(trip.copyWith(bookedSeats: List.unmodifiable(updatedSeats)));
    _bookings.add(booking);
    notifyListeners();
    return booking;
  }

  Trip addTrip({
    required String fromCity,
    required String toCity,
    required DateTime date,
    required String time,
    required double price,
    required String busType,
    required int totalSeats,
  }) {
    _requireRole(UserRole.company);
    final cleanFromCity = fromCity.trim();
    final cleanToCity = toCity.trim();
    if (cleanFromCity.isEmpty || cleanToCity.isEmpty) {
      throw const AppStateException('حدد مدينة الانطلاق والوصول.');
    }
    if (cleanFromCity == cleanToCity) {
      throw const AppStateException('يجب اختيار مدينتين مختلفتين.');
    }
    if (!albrakCities.contains(cleanFromCity) ||
        !albrakCities.contains(cleanToCity)) {
      throw const AppStateException('اختر المدن من القائمة المتاحة.');
    }
    if (date.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      throw const AppStateException('تاريخ الرحلة لا يمكن أن يكون في الماضي.');
    }
    if (!RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(time.trim())) {
      throw const AppStateException('وقت الرحلة غير صالح.');
    }
    if (busType.trim().isEmpty) {
      throw const AppStateException('أكمل وقت الرحلة ونوع الحافلة.');
    }
    if (!price.isFinite || price <= 0 || totalSeats <= 0) {
      throw const AppStateException(
        'السعر وعدد المقاعد يجب أن يكونا أكبر من صفر.',
      );
    }

    final trip = Trip(
      id: _newId('trip'),
      fromCity: cleanFromCity,
      toCity: cleanToCity,
      date: DateTime(date.year, date.month, date.day),
      time: time.trim(),
      price: price,
      busType: busType.trim(),
      driverId: null,
      totalSeats: totalSeats,
      bookedSeats: const [],
      status: TripStatus.scheduled,
    );
    _trips.add(trip);
    notifyListeners();
    return trip;
  }

  void assignDriver({required String tripId, required String driverId}) {
    _requireRole(UserRole.company);
    final trip = _requireTrip(tripId);
    final driver = _users[driverId];
    if (driver == null || driver.role != UserRole.driver) {
      throw const AppStateException('اختر حساب سائق صالحاً.');
    }
    if (trip.status != TripStatus.scheduled) {
      throw const AppStateException('لا يمكن تغيير السائق بعد بدء الرحلة.');
    }

    _replaceTrip(trip.copyWith(driverId: driver.id));
    notifyListeners();
  }

  Booking checkInTicket(String bookingId) {
    final driver = _requireRole(UserRole.driver);
    final booking = _requireBooking(bookingId);
    final trip = _requireTrip(booking.tripId);
    if (trip.driverId != driver.id) {
      throw const AppStateException('يمكن للسائق تأكيد صعود ركاب رحلاته فقط.');
    }
    if (trip.status == TripStatus.completed ||
        trip.status == TripStatus.cancelled) {
      throw const AppStateException('الرحلة منتهية ولا يمكن تسجيل الصعود.');
    }
    if (booking.isCheckedIn) {
      throw const AppStateException('تم تأكيد صعود هذا الراكب مسبقاً.');
    }

    final checkedInBooking = booking.copyWith(isCheckedIn: true);
    _replaceBooking(checkedInBooking);
    notifyListeners();
    return checkedInBooking;
  }

  Trip updateTripStatus({required String tripId, required TripStatus status}) {
    final driver = _requireRole(UserRole.driver);
    final trip = _requireTrip(tripId);
    if (trip.driverId != driver.id) {
      throw const AppStateException('يمكن للسائق تحديث حالة رحلاته فقط.');
    }
    if (!_canTransition(trip.status, status)) {
      throw AppStateException(
        'لا يمكن تغيير حالة الرحلة من ${trip.status.arabicLabel} إلى ${status.arabicLabel}.',
      );
    }

    final updatedTrip = trip.copyWith(status: status);
    _replaceTrip(updatedTrip);
    notifyListeners();
    return updatedTrip;
  }

  bool _canTransition(TripStatus current, TripStatus next) {
    if (current == next) return false;
    return switch (current) {
      TripStatus.scheduled =>
        next == TripStatus.boarding || next == TripStatus.cancelled,
      TripStatus.boarding =>
        next == TripStatus.inProgress || next == TripStatus.cancelled,
      TripStatus.inProgress => next == TripStatus.completed,
      TripStatus.completed || TripStatus.cancelled => false,
    };
  }

  AppUser _requireUser() {
    final user = _currentUser;
    if (user == null) throw const AppStateException('سجل الدخول أولاً.');
    return user;
  }

  AppUser _requireRole(UserRole role) {
    final user = _requireUser();
    if (user.role != role) {
      throw AppStateException(
        'هذه العملية متاحة لحساب ${role.arabicLabel} فقط.',
      );
    }
    return user;
  }

  Trip _requireTrip(String tripId) {
    final trip = _findTrip(tripId);
    if (trip == null) throw const AppStateException('الرحلة غير موجودة.');
    return trip;
  }

  Booking _requireBooking(String bookingId) {
    final user = _requireUser();
    final booking = _bookings.where((item) => item.id == bookingId).firstOrNull;
    if (booking == null) throw const AppStateException('الحجز غير موجود.');
    if (user.role == UserRole.passenger && booking.userId != user.id) {
      throw const AppStateException('لا تملك صلاحية الوصول إلى هذا الحجز.');
    }
    if (user.role == UserRole.driver) {
      final trip = _findTrip(booking.tripId);
      if (trip?.driverId != user.id) {
        throw const AppStateException('لا تملك صلاحية الوصول إلى هذا الحجز.');
      }
    }
    return booking;
  }

  Trip? _findTrip(String tripId) {
    for (final trip in _trips) {
      if (trip.id == tripId) return trip;
    }
    return null;
  }

  void _replaceTrip(Trip replacement) {
    final index = _trips.indexWhere((trip) => trip.id == replacement.id);
    if (index < 0) throw const AppStateException('الرحلة غير موجودة.');
    _trips[index] = replacement;
  }

  void _replaceBooking(Booking replacement) {
    final index = _bookings.indexWhere(
      (booking) => booking.id == replacement.id,
    );
    if (index < 0) throw const AppStateException('الحجز غير موجود.');
    _bookings[index] = replacement;
  }

  String _newId(String prefix) => '$prefix-${_idSequence++}';
}
