class Booking {
  final String id;
  final String tripId;
  final String userId;
  final String passengerName;
  final List<int> seatNumbers;
  final double totalPrice;
  final BookingChannel channel;
  final bool isCheckedIn;
  final DateTime createdAt;

  const Booking({
    required this.id,
    required this.tripId,
    required this.userId,
    required this.passengerName,
    required this.seatNumbers,
    required this.totalPrice,
    required this.channel,
    required this.isCheckedIn,
    required this.createdAt,
  });

  Booking copyWith({bool? isCheckedIn}) => Booking(
    id: id,
    tripId: tripId,
    userId: userId,
    passengerName: passengerName,
    seatNumbers: seatNumbers,
    totalPrice: totalPrice,
    channel: channel,
    isCheckedIn: isCheckedIn ?? this.isCheckedIn,
    createdAt: createdAt,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'tripId': tripId,
    'userId': userId,
    'passengerName': passengerName,
    'seatNumbers': seatNumbers,
    'totalPrice': totalPrice,
    'channel': channel.name,
    'isCheckedIn': isCheckedIn,
    'createdAt': createdAt.toIso8601String(),
  };
}

enum BookingChannel { app, office }

extension BookingChannelLabel on BookingChannel {
  String get arabicLabel => switch (this) {
    BookingChannel.app => 'التطبيق',
    BookingChannel.office => 'المكتب',
  };
}
