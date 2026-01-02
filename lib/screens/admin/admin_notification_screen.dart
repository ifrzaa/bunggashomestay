import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminNotificationScreen extends StatelessWidget {
  const AdminNotificationScreen({super.key});

  // Function to mark all as read
  Future<void> _markAllAsRead(List<DocumentSnapshot> docs) async {
    WriteBatch batch = FirebaseFirestore.instance.batch();
    for (var doc in docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Notifications",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('bookings').snapshots(),
        builder: (context, bookingSnap) {
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, userSnap) {
              if (!bookingSnap.hasData || !userSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              // Combine and filter for Unread
              List<DocumentSnapshot> unread = [];
              unread.addAll(bookingSnap.data!.docs.where((d) => (d.data() as Map)['isRead'] != true));
              unread.addAll(userSnap.data!.docs.where((d) => (d.data() as Map)['isRead'] != true));

              // Sort: Newest at the top
              unread.sort((a, b) {
                var da = (a.data() as Map)['bookingDate'] ?? (a.data() as Map)['createdAt'] ?? Timestamp.now();
                var db = (b.data() as Map)['bookingDate'] ?? (b.data() as Map)['createdAt'] ?? Timestamp.now();
                return db.compareTo(da);
              });

              if (unread.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_off_outlined, size: 60, color: Colors.grey[300]),
                      const SizedBox(height: 10),
                      const Text("No new notifications", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  // --- HEADER ACTION BAR ---
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 15, 20, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("${unread.length} NEW MESSAGES",
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 1.1)),
                        TextButton.icon(
                          onPressed: () => _markAllAsRead(unread),
                          icon: const Icon(Icons.done_all, size: 18),
                          label: const Text("Clear All", style: TextStyle(fontWeight: FontWeight.bold)),
                          style: TextButton.styleFrom(foregroundColor: const Color(0xFF007E8F)),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(left: 15, right: 15, bottom: 120),
                      itemCount: unread.length,
                      itemBuilder: (context, index) {
                        final doc = unread[index];
                        final data = doc.data() as Map<String, dynamic>;
                        final bool isBooking = doc.reference.path.contains('bookings');

                        // Formatting the Date
                        var rawDate = data['bookingDate'] ?? data['createdAt'] ?? Timestamp.now();
                        String timeAgo = DateFormat('h:mm a').format(rawDate.toDate());
                        String dateStr = DateFormat('dd MMM').format(rawDate.toDate());

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: IntrinsicHeight(
                              child: Row(
                                children: [
                                  // Color Indicator side bar
                                  Container(
                                    width: 6,
                                    color: isBooking ? Colors.blueAccent : Colors.tealAccent[700],
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              // Badge
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: isBooking ? Colors.blue[50] : Colors.teal[50],
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  isBooking ? "BOOKING" : "NEW USER",
                                                  style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                      color: isBooking ? Colors.blue[700] : Colors.teal[800]
                                                  ),
                                                ),
                                              ),
                                              Text("$dateStr • $timeAgo", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            isBooking
                                                ? "Unit: ${data['unitTitle'] ?? 'New Stay'}"
                                                : "Name: ${data['firstName'] ?? ''} ${data['lastName'] ?? ''}",
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            isBooking ? "Guest: ${data['customerEmail']}" : "Email: ${data['email']}",
                                            style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Action Button
                                  IconButton(
                                    icon: Icon(Icons.check_circle_outline, color: Colors.grey[300]),
                                    onPressed: () => doc.reference.update({'isRead': true}),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
