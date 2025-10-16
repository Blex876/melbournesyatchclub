import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bookings')),
      body: const Center(child: Text('Bookings')),
    );
  }
}

class BookingService {
  final _db = FirebaseFirestore.instance;

  Future<DocumentReference> createBooking({
    required String userId,
    required String serviceId,
    required Map<String, dynamic> serviceSnapshot,
    required DateTime bookingDate,
    required double totalPrice,
    String? notes,
  }) {
    final docRef = _db.collection('bookings').doc();
    return docRef.set({
      'userId': userId,
      'serviceId': serviceId,
      'serviceSnapshot': serviceSnapshot,
      'bookingDate': Timestamp.fromDate(bookingDate),
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'confirmed',
      'totalPrice': totalPrice,
      'notes': notes ?? '',
    }).then((_) => docRef);
  }

  Stream<QuerySnapshot> bookingsForUser(String uid) {
    return _db.collection('bookings')
      .where('userId', isEqualTo: uid)
      .orderBy('bookingDate', descending: true)
      .snapshots();
  }

  Future<void> cancelBooking(String bookingId, String uid) async {
    final ref = _db.collection('bookings').doc(bookingId);
    await ref.update({'status': 'cancelled'});
  }
}