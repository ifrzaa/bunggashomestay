import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

//screen import
import 'user_bookingdetails_screen.dart';

class UserBookingScreen extends StatefulWidget {
  const UserBookingScreen({super.key});

  @override
  State<UserBookingScreen> createState() => _UserBookingScreenState();
}

class _UserBookingScreenState extends State<UserBookingScreen> {
  bool isUpcoming = true; // State for the toggle

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bookings", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Custom Toggle Button
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _buildTabButton("Upcoming", isUpcoming),
                  _buildTabButton("Past", !isUpcoming),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // List of Bookings
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('bookings')
                    .where(
                  'userId',
                  isEqualTo: FirebaseAuth.instance.currentUser!.uid,
                )
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No bookings found"));
                  }

                  final bookings = snapshot.data!.docs;
                  final now = DateTime.now();

                  // 🔹 Filter upcoming / past
                  final filteredBookings = bookings.where((doc) {
                    // Safety check for null checkOut date
                    if (doc.data() is Map<String, dynamic> && (doc.data() as Map<String, dynamic>)['checkOut'] == null) return false;

                    final checkOut = (doc['checkOut'] as Timestamp).toDate();
                    return isUpcoming
                        ? checkOut.isAfter(now)
                        : checkOut.isBefore(now);
                  }).toList();

                  if (filteredBookings.isEmpty) {
                    return Center(
                      child: Text(
                        isUpcoming ? "No upcoming bookings" : "No past bookings",
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: filteredBookings.length,
                    itemBuilder: (context, index) {
                      final doc = filteredBookings[index];
                      final data = doc.data() as Map<String, dynamic>;

                      final String realDocId = doc.id;
                      final String displayId = data['bookingIdDisplay'] ?? doc.id;
                      final String savedImage = data['unitImage'] ?? '';
                      // Safety check for dates
                      final checkIn = data['checkIn'] != null ? (data['checkIn'] as Timestamp).toDate() : DateTime.now();
                      final checkOut = data['checkOut'] != null ? (data['checkOut'] as Timestamp).toDate() : DateTime.now();

                      // Prepare the data package
                      final Map<String, dynamic> bookingData = Map.from(data);
                      bookingData['docId'] = realDocId;
                      bookingData['bookingIdDisplay'] = displayId;

                      return _buildBookingCard(
                        displayId: displayId, // FIXED: Matches parameter name
                        title: data['unitTitle'] ?? 'Untitled',
                        date: "${DateFormat('MMM dd, yyyy').format(checkIn)} - ${DateFormat('MMM dd, yyyy').format(checkOut)}",
                        imageUrl: savedImage.isNotEmpty
                            ? savedImage
                            : "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267",

                        // Pass the prepared map
                        bookingData: bookingData,
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String text, bool isActive) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if ((text == "Upcoming" && !isUpcoming) || (text == "Past" && isUpcoming)) {
            setState(() => isUpcoming = !isUpcoming);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF007E8F) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookingCard({
    required String displayId,
    required String date,
    required String title,
    required String imageUrl,
    required Map<String, dynamic> bookingData
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 20),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(imageUrl, width: 80, height: 80, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Booking ID: $displayId", style: const TextStyle(fontWeight: FontWeight.bold)), // FIXED: Used displayId
                      const SizedBox(height: 8),
                      Text("Booking Date: $date", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      const SizedBox(height: 8),
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      // We can pass bookingData directly because we added 'docId' in ListView.builder
                      builder: (_) => BookingDetailsScreen(booking: bookingData),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007E8F),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("View Details"),
              ),
            )
          ],
        ),
      ),
    );
  }
}