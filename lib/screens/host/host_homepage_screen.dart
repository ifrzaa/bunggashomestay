import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'host_manage_bookings_screen.dart';
import 'host_manage_units_screen.dart';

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
                    // --- NOTIFICATION BUTTON (FILTERED IN APP TO AVOID FIREBASE ISSUES) ---
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('bookings')
                          .where('hostId', isEqualTo: user.uid)
                          .snapshots(), // Removed strict isRead filter from stream
                      builder: (context, snapshot) {
                        List<DocumentSnapshot> notifications = [];
                        if (snapshot.hasData) {
                          // Filter here instead of in the query to allow old bookings to show
                          notifications = snapshot.data!.docs.where((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            String status = (data['status'] ?? '').toString().toLowerCase();
                            bool isRead = data['isRead'] ?? false; // Default to false if field is missing

                            return (status == 'pending' || status == 'cancelled') && isRead == false;
                          }).toList();

                          notifications.sort((a, b) {
                            Timestamp t1 = (a.data() as Map<String, dynamic>)['createdAt'] ?? Timestamp.now();
                            Timestamp t2 = (b.data() as Map<String, dynamic>)['createdAt'] ?? Timestamp.now();
                            return t2.compareTo(t1);
                          });
                        }

                        return PopupMenuButton<String>(
                          offset: const Offset(0, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          icon: Stack(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(border: Border.all(color: Colors.white), shape: BoxShape.circle),
                                child: const Icon(Icons.notifications_none, color: Colors.white),
                              ),
                              if (notifications.isNotEmpty)
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                                    child: Text('${notifications.length}',
                                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                            ],
                          ),
                          onSelected: (docId) async {
                            // 1. UPDATE FIREBASE: Mark this specific doc as read
                            await FirebaseFirestore.instance
                                .collection('bookings')
                                .doc(docId)
                                .update({'isRead': true});

                            // 2. NAVIGATE: Only after the database update starts
                            if (context.mounted) {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const HostManageBookingsScreen()));
                            }
                          },
                          itemBuilder: (BuildContext context) {
                            if (notifications.isEmpty) {
                              return [const PopupMenuItem(child: Center(child: Text("No new alerts")))];
                            }

                            return notifications.map((doc) {
                              Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                              String guestName = data['guestName'] ?? "Guest";
                              String status = (data['status'] ?? "").toString().toLowerCase();

                              String timeAgo = "";
                              if (data['createdAt'] != null) {
                                DateTime created = (data['createdAt'] as Timestamp).toDate();
                                Duration diff = DateTime.now().difference(created);
                                if (diff.inMinutes < 60) timeAgo = "${diff.inMinutes}m ago";
                                else if (diff.inHours < 24) timeAgo = "${diff.inHours}h ago";
                                else timeAgo = "${diff.inDays}d ago";
                              }

                              return PopupMenuItem<String>(
                                value: doc.id,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          status == "pending" ? Icons.hourglass_top : Icons.cancel_outlined,
                                          color: status == "pending" ? Colors.orange : Colors.red,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            status == "pending" ? "$guestName booking is pending" : "$guestName cancelled booking",
                                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 26, top: 2),
                                      child: Text(timeAgo, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                                    ),
                                    if (notifications.last != doc) const Divider(),
                                  ],
                                ),
                              );
                            }).toList();
                          },
                        );
                      },
                    )
                  ],
                ),
                const SizedBox(height: 25),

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

                        int totalUnits = units.length;
                        Set<String> unavailableUnitIds = {};
                        int pendingCount = 0;
                        int approvedCount = 0;

                        for (var doc in bookings) {
                          final data = doc.data() as Map<String, dynamic>;
                          final status = (data['status'] ?? '').toString().toLowerCase();
                          final unitId = data['unitId'] ?? '';

                          DateTime? checkOut;
                          if (data['checkOut'] != null) {
                            checkOut = (data['checkOut'] as Timestamp).toDate();
                          }

                          if (status == 'rejected' || status == 'cancelled') continue;
                          if (checkOut != null && checkOut.isBefore(now)) continue;

                          if (status == 'pending') pendingCount++;
                          if (status == 'approved') approvedCount++;

                          if (unitId.isNotEmpty) {
                            unavailableUnitIds.add(unitId);
                          }
                        }

                        int available = totalUnits - unavailableUnitIds.length;
                        if (available < 0) available = 0;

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

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                _buildSectionHeader(context, "My Units"),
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

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        GestureDetector(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const HostManageUnitsScreen()));
          },
          child: const Text("View all", style: TextStyle(color: Color(0xFF007E8F), fontWeight: FontWeight.bold)),
        ),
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
