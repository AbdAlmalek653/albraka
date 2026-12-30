class Trip {
  final String id;
  final String fromCity;
  final String toCity;
  final DateTime date;
  final String time;
  final double price;
  final String busType;
  final String? driverId;
  final int totalSeats;
  final List<int> bookedSeats;
  final TripStatus status;

  const Trip({
    required this.id,
    required this.fromCity,
    required this.toCity,
    required this.date,
    required this.time,
    required this.price,
    required this.busType,
    required this.driverId,
    required this.totalSeats,
    required this.bookedSeats,
    required this.status,
  });

  Trip copyWith({
    String? fromCity,
    String? toCity,
    DateTime? date,
    String? time,
    double? price,
    String? busType,
    String? driverId,
    int? totalSeats,
    List<int>? bookedSeats,
    TripStatus? status,
  }) {
    return Trip(
      id: id,
      fromCity: fromCity ?? this.fromCity,
      toCity: toCity ?? this.toCity,
      date: date ?? this.date,
      time: time ?? this.time,
      price: price ?? this.price,
      busType: busType ?? this.busType,
      driverId: driverId ?? this.driverId,
      totalSeats: totalSeats ?? this.totalSeats,
      bookedSeats: bookedSeats ?? this.bookedSeats,
      status: status ?? this.status,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'fromCity': fromCity,
    'toCity': toCity,
    'date': date.toIso8601String(),
    'time': time,
    'price': price,
    'busType': busType,
    'driverId': driverId,
    'totalSeats': totalSeats,
    'bookedSeats': bookedSeats,
    'status': status.name,
  };
}

enum TripStatus { scheduled, boarding, inProgress, completed, cancelled }

extension TripStatusLabel on TripStatus {
  String get arabicLabel => switch (this) {
    TripStatus.scheduled => 'مجدولة',
    TripStatus.boarding => 'الصعود',
    TripStatus.inProgress => 'جارية',
    TripStatus.completed => 'مكتملة',
    TripStatus.cancelled => 'ملغاة',
  };
}
