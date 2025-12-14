import 'package:flutter/material.dart';

//Screen import
import 'main_navigation.dart';

class BookingSubmittedScreen extends StatefulWidget {

  const BookingSubmittedScreen({super.key});

  @override
  State<BookingSubmittedScreen> createState() => _BookingSubmittedScreen();

}

class _BookingSubmittedScreen extends State<BookingSubmittedScreen> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // The screenshot shows "Booking Submitted" in the header area as well
        title: const Text(
          "Booking Submitted",
          style: TextStyle(
            color: Colors.grey, // Often header titles in success screens are subtle
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false, // Hides back button
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            const SizedBox(height: 30),

            // 1. Success Icon
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Color(0xFF007E8F), // Teal color
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 50),
            ),
            const SizedBox(height: 20),

            // 2. Main Title
            const Text(
              "Booking Submitted",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 30),
            const Divider(color: Color(0xFFEEEEEE), thickness: 1),
            const SizedBox(height: 20),

            // 3. Booking Details List
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Item 1: Property
                    _buildDetailItem(
                      title: "Homestay 1.0",
                      subtitle: "1st Floor",
                    ),
                    const SizedBox(height: 20),

                    // Item 2: Room
                    _buildDetailItem(
                      title: "Room",
                      subtitle: "2 room, 1 Guests",
                    ),
                    const SizedBox(height: 20),

                    // Item 3: Date
                    _buildDetailItem(
                      title: "31 Mar - 1 Apr 2024",
                      subtitle: "1 Guests",
                    ),
                    const SizedBox(height: 20),

                    // Item 4: User Info
                    const Text(
                      "Irteira Firza",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "ifrzaa@gmail.com",
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.5),
                    ),
                    Text(
                      "016 876 9768",
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),

            // 4. Bottom Buttons
            const Divider(color: Color(0xFFEEEEEE), thickness: 1),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MainNavigation(initialIndex: 2),
                    ),
                        (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007E8F),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "View Reservation",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MainNavigation(initialIndex: 0),
                    ),
                        (route) => false,
                  );
                },

                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black87,
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Back to home",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 30), // Bottom padding
          ],
        ),
      ),
    );
  }

  // Helper widget for the detail rows
  Widget _buildDetailItem({required String title, required String subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}