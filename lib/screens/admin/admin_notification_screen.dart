import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminNotificationScreen extends StatefulWidget {
  const AdminNotificationScreen({super.key});

  @override
  State<AdminNotificationScreen> createState() => _AdminNotificationScreenState();
}

class _AdminNotificationScreenState extends State<AdminNotificationScreen> {
  bool _showAllHistory = false;

  // Mark all unread items as read
  Future<void> _markAllAsRead(List<DocumentSnapshot> docs) async {
    WriteBatch batch = FirebaseFirestore.instance.batch();
    for (var doc in docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  // Delete notifications that are already read
  Future<void> _clearReadHistory() async {
    final bookingQuery = await FirebaseFirestore.instance.collection('bookings').where('isRead', isEqualTo: true).get();
    final userQuery = await FirebaseFirestore.instance.collection('users').where('isRead', isEqualTo: true).get();
    WriteBatch batch = FirebaseFirestore.instance.batch();
    for (var doc in bookingQuery.docs) batch.delete(doc.reference);
    for (var doc in userQuery.docs) batch.delete(doc.reference);
    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Notifications", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_showAllHistory ? Icons.history : Icons.mark_chat_unread_outlined, color: const Color(0xFF007E8F)),
            onPressed: () => setState(() => _showAllHistory = !_showAllHistory),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
            onPressed: _clearReadHistory,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('bookings').snapshots(),
        builder: (context, bookingSnap) {
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, userSnap) {
              if (!bookingSnap.hasData || !userSnap.hasData) return const Center(child: CircularProgressIndicator());

              List<Map<String, dynamic>> items = [];
              DateTime now = DateTime.now();

              // 1. Process Bookings (New & Upcoming)
              for (var doc in bookingSnap.data!.docs) {
                final data = doc.data() as Map<String, dynamic>;
                bool unread = data['isRead'] != true;

                if (_showAllHistory || unread) {
                  items.add({
                    'doc': doc,
                    'type': 'BOOKING',
                    'title': "Unit: ${data['unitTitle'] ?? 'New Stay'}",
                    'subtitle': "Guest: ${data['customerEmail']}",
                    'time': data['bookingDate'] ?? data['createdAt'] ?? Timestamp.now(),
                    'isRead': !unread,
                  });
                }
              }

              // 2. Process New Users
              for (var doc in userSnap.data!.docs) {
                final data = doc.data() as Map<String, dynamic>;
                bool unread = data['isRead'] != true;

                if (_showAllHistory || unread) {
                  items.add({
                    'doc': doc,
                    'type': 'NEW USER',
                    'title': "New Registration",
                    'subtitle': "Email: ${data['email']}",
                    'time': data['createdAt'] ?? Timestamp.now(),
                    'isRead': !unread,
                  });
                }
              }

              // Sort newest first
              items.sort((a, b) => (b['time'] as Timestamp).compareTo(a['time'] as Timestamp));

              if (items.isEmpty) return const Center(child: Text("No new notifications", style: TextStyle(color: Colors.grey)));

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_showAllHistory ? "HISTORY" : "NEW MESSAGES", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
                        if (!_showAllHistory)
                          TextButton(onPressed: () => _markAllAsRead(items.map((e) => e['doc'] as DocumentSnapshot).toList()), child: const Text("Mark All Read")),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(left: 15, right: 15, bottom: 120),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final doc = item['doc'] as DocumentSnapshot;
                        final bool isRead = item['isRead'];
                        String date = DateFormat('dd MMM, h:mm a').format((item['time'] as Timestamp).toDate());

                        return Opacity(
                          opacity: isRead ? 0.6 : 1.0,
                          child: Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: item['type'] == 'BOOKING' ? Colors.blue[50] : Colors.teal[50],
                                child: Icon(item['type'] == 'BOOKING' ? Icons.hotel : Icons.person_add, color: item['type'] == 'BOOKING' ? Colors.blue : Colors.teal),
                              ),
                              title: Text(item['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text("${item['subtitle']}\n$date", style: const TextStyle(fontSize: 12)),
                              trailing: !isRead
                                  ? IconButton(icon: const Icon(Icons.check_circle_outline, color: Colors.green), onPressed: () => doc.reference.update({'isRead': true}))
                                  : IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => doc.reference.delete()),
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
