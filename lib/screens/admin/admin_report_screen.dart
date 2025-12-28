import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/booking_service.dart';
import '../../services/homestay_service.dart';

class AdminReportScreen extends StatelessWidget {
  const AdminReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final BookingService bookingService = BookingService();
    final HomestayService homestayService = HomestayService();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Reports", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Latest Customers", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            StreamBuilder<QuerySnapshot>(
              stream: bookingService.streamAllBookings(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CircularProgressIndicator();
                final bookings = snapshot.data!.docs.take(5).toList();
                return Column(
                  children: bookings.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(backgroundColor: Color(0xFF007E8F), child: Icon(Icons.person, color: Colors.white)),
                      title: Text(data['customerEmail'] ?? "Guest"),
                      trailing: Text("RM ${data['totalPrice']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 30),
            const Text("Top Units", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            StreamBuilder<QuerySnapshot>(
              stream: homestayService.streamUnits(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox();
                final units = snapshot.data!.docs.take(5).toList();
                return Column(
                  children: units.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(data['title'] ?? "Unit", style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text("${data['reviews'] ?? 0} bookings", style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}