import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/ticket_model.dart';
import '../models/trip_model.dart';

class BookingException implements Exception {
  final String message;
  BookingException(this.message);

  @override
  String toString() => message;
}

class BookingService {
  final FirebaseFirestore _db;

  BookingService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  /// يؤكد حجز المقاعد ذرياً (Atomic) ويعيد التذكرة المُنشأة
  Future<TicketModel> bookSeats({
    required TripModel trip,
    required String userId,
    required List<int> selectedSeats,
  }) async {
    if (selectedSeats.isEmpty) {
      throw BookingException('اختر مقعداً واحداً على الأقل.');
    }

    final sortedSeats = List<int>.from(selectedSeats)..sort();
    final tripRef = _db.collection('trips').doc(trip.id);
    final ticketRef = _db.collection('tickets').doc(); // يولد ID مسبقاً للـ QR

    final now = DateTime.now();
    final qrPayload = jsonEncode({
      'v': 1,
      'ticketId': ticketRef.id,
      'tripId': trip.id,
      'userId': userId,
      'seats': sortedSeats,
    });

    final totalPrice = sortedSeats.length * trip.price;

    final ticket = TicketModel(
      id: ticketRef.id,
      tripId: trip.id,
      userId: userId,
      fromCity: trip.fromCity,
      toCity: trip.toCity,
      departureTime: trip.departureTime,
      seats: sortedSeats,
      totalPrice: totalPrice,
      status: 'confirmed',
      qrPayload: qrPayload,
      createdAt: now,
    );

    await _db.runTransaction((tx) async {
      final tripSnap = await tx.get(tripRef);
      if (!tripSnap.exists) {
        throw BookingException('الرحلة غير موجودة.');
      }

      final data = tripSnap.data()!;
      final totalSeats = (data['totalSeats'] as num?)?.toInt() ?? 0;
      final bookedSeats = List<int>.from(data['bookedSeats'] ?? []);

      for (final seat in sortedSeats) {
        if (seat < 1 || seat > totalSeats) {
          throw BookingException('رقم المقعد $seat غير صالح.');
        }
        if (bookedSeats.contains(seat)) {
          throw BookingException('المقعد $seat تم حجزه للتو. اختر مقعداً آخر.');
        }
      }

      final updatedBookedSeats = {...bookedSeats, ...sortedSeats}.toList()
        ..sort();

      tx.update(tripRef, {
        'bookedSeats': updatedBookedSeats,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      tx.set(ticketRef, {
        ...ticket.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    return ticket;
  }

  /// جلب تذاكر المستخدم مرتبة من الأحدث
  Stream<List<TicketModel>> watchUserTickets(String userId) {
    return _db
        .collection('tickets')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map((doc) {
            final d = doc.data();
            final dep = d['departureTime'];
            final depDate = dep is Timestamp
                ? dep.toDate()
                : DateTime.tryParse(dep.toString()) ?? DateTime.now();
            final created = d['createdAt'];
            final createdDate = created is Timestamp
                ? created.toDate()
                : DateTime.now();

            return TicketModel(
              id: doc.id,
              tripId: d['tripId'] ?? '',
              userId: d['userId'] ?? '',
              fromCity: d['fromCity'] ?? '',
              toCity: d['toCity'] ?? '',
              departureTime: depDate,
              seats: List<int>.from(d['seats'] ?? []),
              totalPrice: (d['totalPrice'] as num?)?.toDouble() ?? 0,
              status: d['status'] ?? 'confirmed',
              qrPayload: d['qrPayload'] ?? '',
              createdAt: createdDate,
            );
          }).toList(),
        );
  }
}
