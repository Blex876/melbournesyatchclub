import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/booking_screen.dart';

class BookingsListScreen extends StatelessWidget {
  final String uid;
  const BookingsListScreen({Key? key, required this.uid}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: BookingService().bookingsForUser(uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (ctx, i) {
            final b = docs[i].data() as Map<String, dynamic>;
            return ListTile(
              leading: Image.network(b['serviceSnapshot']['imageUrl'] ?? ''),
              title: Text(b['serviceSnapshot']['title'] ?? ''),
              subtitle: Text('${(b['bookingDate'] as Timestamp).toDate()} - ${b['status']}'),
              trailing: PopupMenuButton(
                itemBuilder: (_) => [
                  const PopupMenuItem(child: Text('Share Receipt'), value: 'share'),
                  const PopupMenuItem(child: Text('Cancel'), value: 'cancel'),
                ],
                onSelected: (v) async {
                  if (v == 'cancel') {
                    await BookingService().cancelBooking(docs[i].id, uid);
                  } else if (v == 'share') {
                    // generate pdf and share
                  }
                },
              ),
            );
          },
        );
      },
    );
  }
}