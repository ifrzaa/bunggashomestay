import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Import the Reviews Screen
import 'reviews_screen.dart';

class UserNotificationScreen extends StatefulWidget {
  const UserNotificationScreen({super.key});

  @override
  State<UserNotificationScreen> createState() => _UserNotificationScreenState();
}

class _UserNotificationScreenState extends State<UserNotificationScreen> {
  bool _showAllHistory = false; // Toggle state for filtering

  // Mark all visible unread items as read
  Future<void> _markAllAsRead(List<DocumentSnapshot> docs) async {
    WriteBatch batch = FirebaseFirestore.instance.batch();
    for (var doc in docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }

  // Delete notifications that are already read
  Future<void> _clearReadHistory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final query = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .where('read', isEqualTo: true)
        .get();

    WriteBatch batch = FirebaseFirestore.instance.batch();
    for (var doc in query.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Read notifications cleared")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Notifications",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Toggle History Icon
          IconButton(
            icon: Icon(
                _showAllHistory ? Icons.history : Icons.mark_chat_unread_outlined,
                color: const Color(0xFF007E8F)),
            tooltip: _showAllHistory ? "Show Unread Only" : "Show All History",
            onPressed: () => setState(() => _showAllHistory = !_showAllHistory),
          ),
          // Clear Read History Icon
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
            tooltip: "Clear Read Messages",
            onPressed: _clearReadHistory,
          ),
        ],
      ),
      body: user == null
          ? const Center(child: Text("Please login to see notifications"))
          : StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('notifications')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Filter logic
          List<DocumentSnapshot> visibleDocs = [];
          List<DocumentSnapshot> unreadDocs = [];

          if (snapshot.hasData) {
            for (var doc in snapshot.data!.docs) {
              final data = doc.data() as Map<String, dynamic>;
              bool isRead = data['read'] == true;

              if (!isRead) unreadDocs.add(doc);

              if (_showAllHistory || !isRead) {
                visibleDocs.add(doc);
              }
            }
          }

          if (visibleDocs.isEmpty) {
            return Center(
                child: Text(
                    _showAllHistory ? "No notifications" : "No new notifications",
                    style: const TextStyle(color: Colors.grey)));
          }

          return Column(
            children: [
              // Header Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                        _showAllHistory ? "HISTORY" : "NEW MESSAGES",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)),
                    if (!_showAllHistory && unreadDocs.isNotEmpty)
                      TextButton(
                          onPressed: () => _markAllAsRead(unreadDocs),
                          child: const Text("Mark All Read")),
                  ],
                ),
              ),

              // List Section
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: visibleDocs.length,
                  itemBuilder: (context, index) {
                    final doc = visibleDocs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final bool isRead = data['read'] == true;

                    // Format Timestamp
                    String dateStr = "";
                    if (data['timestamp'] != null) {
                      Timestamp t = data['timestamp'];
                      dateStr = DateFormat('dd MMM, h:mm a').format(t.toDate());
                    }

                    // Action Callbacks
                    VoidCallback onMarkRead = () => doc.reference.update({'read': true});
                    VoidCallback onDelete = () => doc.reference.delete();

                    // Decide card style with Opacity wrapper
                    Widget card;
                    if (data['type'] == 'review') {
                      card = _buildReviewCard(context, data, dateStr, isRead, onMarkRead, onDelete);
                    } else {
                      card = _buildNotificationCard(
                        title: data['title'] ?? 'Notification',
                        body: data['body'] ?? '',
                        date: dateStr,
                        imageUrl: data['imageUrl'] ?? 'https://via.placeholder.com/100',
                        isOffer: data['type'] == 'offer',
                        isRead: isRead,
                        onMarkRead: onMarkRead,
                        onDelete: onDelete,
                      );
                    }

                    return Opacity(
                      opacity: isRead ? 0.6 : 1.0,
                      child: card,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // 1. Standard Notification Card (Updated)
  Widget _buildNotificationCard({
    required String title,
    required String body,
    required String date,
    required String imageUrl,
    required bool isOffer,
    required bool isRead,
    required VoidCallback onMarkRead,
    required VoidCallback onDelete,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF90B4BC).withOpacity(0.8),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            imageUrl,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder: (c, o, s) => Container(
                color: Colors.grey,
                width: 60,
                height: 60,
                child: const Icon(Icons.error)),
          ),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  if (isOffer) const Icon(Icons.verified, size: 14, color: Colors.orange),
                  if (isOffer) const SizedBox(width: 5),
                  Flexible(
                    child: Text(title,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ],
              ),
            ),
            // Date
            Text(date, style: const TextStyle(fontSize: 10, color: Colors.black54)),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(body,
              style: const TextStyle(fontSize: 12, color: Colors.black87),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
        ),
        // Trailing Action: Mark Read or Delete
        trailing: !isRead
            ? IconButton(
            icon: const Icon(Icons.check_circle_outline, color: Colors.greenAccent),
            onPressed: onMarkRead)
            : IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: onDelete),
      ),
    );
  }

  // 2. Special Review Card Style (Updated)
  Widget _buildReviewCard(
      BuildContext context,
      Map<String, dynamic> data,
      String date,
      bool isRead,
      VoidCallback onMarkRead,
      VoidCallback onDelete) {

    return GestureDetector(
      onTap: () {
        String unitId = data['unitId'] ?? 'unit_123_placeholder';
        // Mark as read when tapping to view
        if (!isRead) onMarkRead();

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReviewsScreen(unitId: unitId),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.rate_review, color: Colors.black87),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(data['title'] ?? "Review Request",
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    data['body'] ?? "How was your stay? Share your feedback!",
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ],
              ),
            ),
            // Action Button Column
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                !isRead
                    ? IconButton(
                    icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                    onPressed: onMarkRead)
                    : IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: onDelete),
              ],
            )
          ],
        ),
      ),
    );
  }
}