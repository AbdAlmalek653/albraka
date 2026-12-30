class TripModel {
  final String id;
  final String fromCity;
  final String toCity;
  final DateTime departureTime;
  final double price;
  final int totalSeats;
  final List<int> bookedSeats;

  TripModel({
    required this.id,
    required this.fromCity,
    required this.toCity,
    required this.departureTime,
    required this.price,
    required this.totalSeats,
    required this.bookedSeats,
  });

  factory TripModel.fromMap(String id, Map<String, dynamic> map) {
    return TripModel(
      id: id,
      fromCity: map['fromCity'] ?? '',
      toCity: map['toCity'] ?? '',
      departureTime: DateTime.parse(map['departureTime']),
      price: (map['price'] as num).toDouble(),
      totalSeats: map['totalSeats'] ?? 0,
      bookedSeats: List<int>.from(map['bookedSeats'] ?? []),
    );
  }
}
