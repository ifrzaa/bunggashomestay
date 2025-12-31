import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HostHomepageScreen extends StatelessWidget {
  const HostHomepageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(child: Text("Please login to view dashboard"));
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
            decoration: const BoxDecoration(
              color: Color(0xFF007E8F),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Hey Host 👋", style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 5),
                        Text(user.displayName ?? "Welcome back!",
                            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(border: Border.all(color: Colors.white), shape: BoxShape.circle),
                      child: const Icon(Icons.notifications_none, color: Colors.white),
                    )
                  ],
                ),
                const SizedBox(height: 25),

                // ============================================================
                // SMART STATS CALCULATION
                // ============================================================
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('units')
                      .where('hostId', isEqualTo: user.uid)
                      .snapshots(),
                  builder: (context, unitSnapshot) {

                    return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('bookings')
                          .where('hostId', isEqualTo: user.uid)
                          .snapshots(),
                      builder: (context, bookingSnapshot) {
                        if (!unitSnapshot.hasData || !bookingSnapshot.hasData) {
                          return const Center(child: CircularProgressIndicator(color: Colors.white));
                        }

                        final units = unitSnapshot.data!.docs;
                        final bookings = bookingSnapshot.data!.docs;
                        final now = DateTime.now();

                        // 1. Total Units
                        int totalUnits = units.length;

                        // 2. Identify Units that are NOT available
                        // We use a Set to ensure we don't count the same unit twice
                        Set<String> unavailableUnitIds = {};

                        int pendingCount = 0;
                        int approvedCount = 0;

                        for (var doc in bookings) {
                          final data = doc.data() as Map<String, dynamic>;
                          final status = data['status'] ?? '';
                          final unitId = data['unitId'] ?? '';

                          // Convert Firestore Timestamp to DateTime
                          DateTime? checkOut;
                          if (data['checkOut'] != null) {
                            checkOut = (data['checkOut'] as Timestamp).toDate();
                          }

                          // LOGIC:
                          // - Ignore Rejected/Cancelled
                          // - Ignore Past Bookings (checkOut < now)
                          if (status == 'Rejected' || status == 'Cancelled') continue;
                          if (checkOut != null && checkOut.isBefore(now)) continue;

                          // If we are here, the booking is Active (Pending or Approved)
                          if (status == 'Pending') pendingCount++;
                          if (status == 'Approved') approvedCount++;

                          // Mark this unit as "Busy" for the Available calculation
                          if (unitId.isNotEmpty) {
                            unavailableUnitIds.add(unitId);
                          }
                        }

                        // 3. Calculate Available
                        // Available = Total Units - Unique Units that have active bookings
                        int available = totalUnits - unavailableUnitIds.length;
                        if (available < 0) available = 0; // Safety clamp

                        return Column(
                          children: [
                            Row(
                              children: [
                                _buildStatCard("Available", "$available", Colors.green),
                                const SizedBox(width: 15),
                                _buildStatCard("Booked", "$approvedCount", Colors.orange),
                              ],
                            ),
                            const SizedBox(height: 15),
                            Row(
                              children: [
                                _buildStatCard("Pending", "$pendingCount", Colors.red),
                                const SizedBox(width: 15),
                                _buildStatCard("All Units", "$totalUnits", Colors.grey),
                              ],
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),

          // RECENT UNITS LIST
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                _buildSectionHeader("My Units"),
                const SizedBox(height: 10),
                SizedBox(
                  height: 240,
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('units')
                        .where('hostId', isEqualTo: user.uid)
                        .orderBy('createdAt', descending: true)
                        .limit(5)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No units added yet."));

                      return ListView(
                        scrollDirection: Axis.horizontal,
                        children: snapshot.data!.docs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return _buildUnitCardHorizontal(
                            data['title'] ?? "Untitled",
                            data['floor'] ?? "Unknown",
                            "RM${data['pricePerNight'] ?? 0}",
                            data['imageUrl'] ?? "",
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String count, Color dotColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Icon(Icons.circle, size: 12, color: dotColor), const SizedBox(width: 8), Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))]),
            const SizedBox(height: 10),
            Text(count, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const Text("View all", style: TextStyle(color: Color(0xFF007E8F), fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildUnitCardHorizontal(String title, String floor, String price, String imgUrl) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 15, bottom: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: imgUrl.isNotEmpty
                ? Image.network(imgUrl, height: 120, width: double.infinity, fit: BoxFit.cover)
                : Container(height: 120, color: Colors.grey[300], child: const Icon(Icons.image)),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(floor, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("$price/night", style: const TextStyle(color: Color(0xFF007E8F), fontWeight: FontWeight.bold)),
                    const Row(children: [Icon(Icons.star, size: 14, color: Colors.amber), Text("4.8", style: TextStyle(fontSize: 12))])
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}