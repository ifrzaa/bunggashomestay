import 'package:flutter/material.dart';

class UserNotificationScreen extends StatelessWidget {
  const UserNotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Notification", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildNotificationCard(
            title: "Booking Confirmation",
            body: "Your booking at [Hotel Name] is confirmed! Check-in details inside",
            date: "4/4/24",
            imageUrl: "https://images.unsplash.com/photo-1518780664697-55e3ad937233?w=100",
            isOffer: false,
          ),
          _buildNotificationCard(
            title: "Special Offer",
            body: "Hi, we have good news for you! Get 50% off all products in our store.",
            date: "4/4/24",
            imageUrl: "https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=100",
            isOffer: true,
          ),
          Container(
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
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.rate_review, color: Colors.black87),
                ),
                const SizedBox(width: 15),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Review Request", style: TextStyle(fontWeight: FontWeight.bold)),
                          Text("4/4/24", style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                      SizedBox(height: 5),
                      Text("How was your stay? Share your feedback and help us improve!", style: TextStyle(color: Colors.black54, fontSize: 13)),
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildNotificationCard({required String title, required String body, required String date, required String imageUrl, required bool isOffer}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF90B4BC).withOpacity(0.8), // Muted teal background for notifications
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(imageUrl, width: 60, height: 60, fit: BoxFit.cover),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (isOffer) const Icon(Icons.verified, size: 14, color: Colors.orange),
                if (isOffer) const SizedBox(width: 5),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
            Text(date, style: const TextStyle(fontSize: 10, color: Colors.black54)),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(body, style: const TextStyle(fontSize: 12, color: Colors.black87), maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}