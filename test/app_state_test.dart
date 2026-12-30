import 'package:flutter_test/flutter_test.dart';

import 'package:albrak/models/app_user.dart';
import 'package:albrak/models/booking.dart';
import 'package:albrak/models/trip.dart';
import 'package:albrak/services/app_state.dart';

void main() {
  test('demo login validates the selected role', () {
    final state = AppState();

    final user = state.login(
      identifier: 'passenger@albrak.test',
      password: AppState.demoPassword,
      role: UserRole.passenger,
    );
    expect(user.role, UserRole.passenger);

    expect(
      () => state.login(
        identifier: 'passenger@albrak.test',
        password: AppState.demoPassword,
        role: UserRole.company,
      ),
      throwsA(isA<AppStateException>()),
    );
  });

  test(
    'new accounts are assigned the selected role and unique credentials',
    () {
      final state = AppState();
      final user = state.createAccount(
        name: 'مها',
        phone: '0912345678',
        email: 'MAHA@EXAMPLE.TEST',
        password: 'secure1',
        role: UserRole.driver,
      );

      expect(state.currentUser?.id, user.id);
      expect(user.email, 'maha@example.test');
      expect(user.role, UserRole.driver);
      expect(
        () => state.createAccount(
          name: 'مها أخرى',
          phone: '0912345678',
          email: 'other@example.test',
          password: 'secure1',
          role: UserRole.passenger,
        ),
        throwsA(isA<AppStateException>()),
      );
    },
  );

  test('booking reserves seats once and appears in the passenger account', () {
    final state = AppState();
    state.login(
      identifier: 'passenger@albrak.test',
      password: AppState.demoPassword,
      role: UserRole.passenger,
    );
    final trip = state.trips.first;

    final booking = state.createBooking(tripId: trip.id, seatNumbers: [1, 4]);

    expect(booking.channel, BookingChannel.app);
    expect(booking.seatNumbers, [1, 4]);
    expect(booking.totalPrice, trip.price * 2);
    expect(state.currentUserBookings, contains(booking));
    expect(state.tripById(trip.id)?.bookedSeats, containsAll([1, 4]));
    expect(
      () => state.createBooking(tripId: trip.id, seatNumbers: [4]),
      throwsA(isA<AppStateException>()),
    );
  });

  test('company can create office bookings and a driver can check them in', () {
    final state = AppState();
    state.login(
      identifier: 'company@albrak.test',
      password: AppState.demoPassword,
      role: UserRole.company,
    );
    final trip = state.addTrip(
      fromCity: 'دمشق',
      toCity: 'حلب',
      date: state.sampleTravelDate,
      time: '09:30',
      price: 90,
      busType: 'VIP',
      totalSeats: 24,
    );
    final driver = state.companyDrivers.first;
    final passenger = state.companyPassengers.first;
    state.assignDriver(tripId: trip.id, driverId: driver.id);
    final booking = state.createBooking(
      tripId: trip.id,
      seatNumbers: [6],
      channel: BookingChannel.office,
      passengerId: passenger.id,
    );

    expect(booking.channel, BookingChannel.office);
    expect(state.companyBookings, contains(booking));
    expect(
      () => state.checkInTicket(booking.id),
      throwsA(isA<AppStateException>()),
    );
    expect(
      () =>
          state.updateTripStatus(tripId: trip.id, status: TripStatus.boarding),
      throwsA(isA<AppStateException>()),
    );

    state.logout();
    state.login(
      identifier: driver.email,
      password: AppState.demoPassword,
      role: UserRole.driver,
    );
    state.updateTripStatus(tripId: trip.id, status: TripStatus.boarding);
    final checkedIn = state.checkInTicket(booking.id);

    expect(checkedIn.isCheckedIn, isTrue);
    expect(
      () => state.checkInTicket(booking.id),
      throwsA(isA<AppStateException>()),
    );
  });

  test('drivers cannot create company trips or change another driver trip', () {
    final state = AppState();
    state.login(
      identifier: 'driver@albrak.test',
      password: AppState.demoPassword,
      role: UserRole.driver,
    );

    expect(
      () => state.addTrip(
        fromCity: 'دمشق',
        toCity: 'حلب',
        date: state.sampleTravelDate,
        time: '08:00',
        price: 50,
        busType: 'VIP',
        totalSeats: 20,
      ),
      throwsA(isA<AppStateException>()),
    );
    expect(
      () => state.updateTripStatus(
        tripId: 'trip-aleppo-idlib',
        status: TripStatus.boarding,
      ),
      throwsA(isA<AppStateException>()),
    );
  });
}
