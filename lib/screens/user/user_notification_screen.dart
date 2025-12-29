import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Add intl package for date formatting

class UserNotificationScreen extends StatelessWidget {
  const UserNotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => Navigator.pop(context), // [cite: 2]
        ),
        title: const Text("Notification", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: false,
      ),
      // Use StreamBuilder to listen to live data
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

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No notifications yet"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16), // [cite: 3]
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final data = snapshot.data!.docs[index].data() as Map<String, dynamic>;

              // Format Timestamp to Date String
              String dateStr = "";
              if (data['timestamp'] != null) {
                Timestamp t = data['timestamp'];
                dateStr = DateFormat('MM/dd/yy').format(t.toDate());
              }

              // Decide which card style to show based on type
              if (data['type'] == 'review') {
                return _buildReviewCard(data, dateStr);
              } else {
                return _buildNotificationCard(
                  title: data['title'] ?? 'Notification',
                  body: data['body'] ?? '',
                  date: dateStr,
                  imageUrl: data['imageUrl'] ?? 'https://via.placeholder.com/100', // Fallback image
                  isOffer: data['type'] == 'offer',
                );
              }
            },
          );
        },
      ),
    );
  }

  // 1. Standard Notification Card (Booking updates, offers, etc.)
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
        color: const Color(0xFF90B4BC).withOpacity(0.8), // Muted teal background
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12), // [cite: 13]
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            imageUrl,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorBuilder: (c, o, s) => Container(color: Colors.grey, width: 60, height: 60, child: const Icon(Icons.error)),
          ),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (isOffer) const Icon(Icons.verified, size: 14, color: Colors.orange), // [cite: 14]
                if (isOffer) const SizedBox(width: 5),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
            Text(date, style: const TextStyle(fontSize: 10, color: Colors.black54)), // [cite: 15]
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(body, style: const TextStyle(fontSize: 12, color: Colors.black87), maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }

  // 2. Special Review Card Style
  Widget _buildReviewCard(Map<String, dynamic> data, String date) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)), // [cite: 7]
            child: const Icon(Icons.rate_review, color: Colors.black87),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // [cite: 8]
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(data['title'] ?? "Review Request", style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)), // [cite: 9]
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  data['body'] ?? "How was your stay? Share your feedback!",
                  style: const TextStyle(color: Colors.black54, fontSize: 13), // [cite: 10-11]
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}