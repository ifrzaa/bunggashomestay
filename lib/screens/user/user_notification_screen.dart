import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Import the Reviews Screen
import 'reviews_screen.dart';

class UserNotificationScreen extends StatelessWidget {
  const UserNotificationScreen({super.key});

  // --- NEW: Function to clear all notifications ---
  Future<void> _clearAllNotifications(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final collection = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('notifications');

    try {
      // Get all documents in the collection
      final snapshot = await collection.get();

      if (snapshot.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No notifications to clear")),
        );
        return;
      }

      // Use a batch to delete multiple documents efficiently
      WriteBatch batch = FirebaseFirestore.instance.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All notifications cleared")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error clearing notifications: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
          leading: IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => Navigator.pop(context), // [cite: 68]
    ),
    title: const Text("Notification",
    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    centerTitle: false,
    // --- NEW: Add Action Button ---
    actions: [
    IconButton(
    icon: const Icon(Icons.delete_outline, color: Colors.red),
    tooltip: "Clear All",
    onPressed: () => _showClearConfirmation(context),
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
    .snapshots(), // [cite: 69]
    builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
    return const Center(child: CircularProgressIndicator());
    }

    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
    return const Center(child: Text("No notifications yet"));
    }

    return ListView.builder(
   padding: const EdgeInsets.all(16), // [cite: 70]
    itemCount: snapshot.data!.docs.length,
    itemBuilder: (context, index) {
    final data = snapshot.data!.docs[index].data()
    as Map<String, dynamic>;

    // Format Timestamp
    String dateStr = "";
    if (data['timestamp'] != null) {
    Timestamp t = data['timestamp'];
    dateStr = DateFormat('MM/dd/yy').format(t.toDate());
    }

    // Decide card style
    if (data['type'] == 'review') {
    return _buildReviewCard(context, data, dateStr);
    } else {
    return _buildNotificationCard(
    title: data['title'] ?? 'Notification',
    body: data['body'] ?? '',
    date: dateStr,
    imageUrl: data['imageUrl'] ??
    'https://via.placeholder.com/100',
    isOffer: data['type'] == 'offer',
    );
    }
    },
    );
    },
    ),
    );
  }

  // Optional: Confirmation Dialog before deleting
  void _showClearConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Clear Notifications?"),
        content: const Text("Are you sure you want to delete all notifications? This cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // Close dialog
              _clearAllNotifications(context); // Call delete function
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Clear All"),
          ),
        ],
      ),
    );
  }

  // 1. Standard Notification Card
  Widget _buildNotificationCard({
    required String title,
    required String body,
    required String date,
    required String imageUrl,
    required bool isOffer,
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
    Row(
    children: [
    if (isOffer)
    const Icon(Icons.verified,
  size: 14, color: Colors.orange),
    if (isOffer) const SizedBox(width: 5),
    Text(title,
    style: const TextStyle(
    fontWeight: FontWeight.bold, fontSize: 14)),
    ],
    ),
    Text(date,
    style: const TextStyle(
    fontSize: 10, color: Colors.black54)),
    ],
    ),
    subtitle: Padding(
    padding: const EdgeInsets.only(top: 4.0),
    child: Text(body,
    style: const TextStyle(fontSize: 12, color: Colors.black87),
    maxLines: 2,
    overflow: TextOverflow.ellipsis),
    ),
    ),
    );
    }

  // 2. Special Review Card Style
  Widget _buildReviewCard(
      BuildContext context, Map<String, dynamic> data, String date) {
    return GestureDetector(
        onTap: () {
         String unitId = data['unitId'] ?? 'unit_123_placeholder';

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReviewsScreen(unitId: unitId),
            ),
          );
        },
        child: Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade100),
                boxShadow: [
            BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2))
    ],
    ),
    child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
    color: Colors.grey[200],
    borderRadius: BorderRadius.circular(12)),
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
    style: const TextStyle(
   fontWeight: FontWeight.bold)),
    Text(date,
    style: const TextStyle(
    color: Colors.grey, fontSize: 12)),
    ],
    ),
    const SizedBox(height: 5),
    Text(
    data['body'] ?? "How was your stay? Share your feedback!",
    style: const TextStyle(
   color: Colors.black54, fontSize: 13),
    ),
    ],
    ),
    )
    ],
    ),
    ),
    );
  }
}