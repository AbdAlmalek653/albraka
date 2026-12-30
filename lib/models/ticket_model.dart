import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class TicketModel {
  final String id;
  final String tripId;
  final String userId;
  final String fromCity;
  final String toCity;
  final DateTime departureTime;
  final List<int> seats;
  final double totalPrice;
  final String status; // confirmed | cancelled | boarded
  final String qrPayload;
  final DateTime createdAt;

  TicketModel({
    required this.id,
    required this.tripId,
    required this.userId,
    required this.fromCity,
    required this.toCity,
    required this.departureTime,
    required this.seats,
    required this.totalPrice,
    required this.status,
    required this.qrPayload,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'tripId': tripId,
      'userId': userId,
      'fromCity': fromCity,
      'toCity': toCity,
      'departureTime': Timestamp.fromDate(departureTime),
      'seats': seats,
      'totalPrice': totalPrice,
      'status': status,
      'qrPayload': qrPayload,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// نص مشفر/منسق يوضع داخل QrImageView
  String toJsonQr() => jsonEncode({
    'ticketId': id,
    'tripId': tripId,
    'userId': userId,
    'seats': seats,
  });
}
