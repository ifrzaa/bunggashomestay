import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'main_navigation.dart';

class BookingSubmittedScreen extends StatelessWidget {
  // 1. Accept the data passed from the previous screen
  final Map<String, dynamic> bookingData;

  const BookingSubmittedScreen({super.key, required this.bookingData});

  @override
  Widget build(BuildContext context) {
    // 2. Extract Data
    final title = bookingData['unitTitle'] ?? 'Homestay';
    final floor = bookingData['unitFloor'] ?? 'Ground Floor';
    final bedroom = bookingData['unitBedroom'] ?? '1';
    final guests = bookingData['guests'] ?? 1;

    // Dates
    final DateTime checkIn = bookingData['checkIn'] ?? DateTime.now();
    final DateTime checkOut = bookingData['checkOut'] ?? DateTime.now();
    final String dateRange = "${DateFormat('d MMM').format(checkIn)} - ${DateFormat('d MMM yyyy').format(checkOut)}";

    // User Info
    final user = FirebaseAuth.instance.currentUser;
    final String userName = user?.displayName ?? "Guest User";
    final String userEmail = user?.email ?? "No email provided";

    // Theme Color
    const Color primaryColor = Color(0xFF007E8F);
    const Color backgroundColor = Color(0xFFF8F9FA);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // --- Success Animation/Icon ---
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1), // Outer glow
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: const BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        )
                      ],
                    ),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 40),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              "Booking Submitted!",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Your request has been sent to the host.\nYou will receive a confirmation soon.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            // --- Booking Details Card ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Property Info
                  _buildIconRow(
                    icon: Icons.home_rounded,
                    title: title,
                    subtitle: "$floor • $bedroom Bedroom",
                    iconColor: Colors.orangeAccent,
                  ),
                  const SizedBox(height: 20),

                  // Date Info
                  _buildIconRow(
                    icon: Icons.calendar_month_rounded,
                    title: dateRange,
                    subtitle: "Check-in after 2:00 PM",
                    iconColor: Colors.blueAccent,
                  ),
                  const SizedBox(height: 20),

                  // Guest Info
                  _buildIconRow(
                    icon: Icons.group_rounded,
                    title: "$guests Guests",
                    subtitle: "Standard booking",
                    iconColor: Colors.purpleAccent,
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Divider(height: 1),
                  ),

                  // User Info Section
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.grey[200],
                        child: Text(
                          userName.isNotEmpty ? userName[0].toUpperCase() : "G",
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Booked by",
                              style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              userName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            Text(
                              userEmail,
                              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 40),

            // --- Action Buttons ---
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const MainNavigation(initialIndex: 2)),
                        (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 5,
                  shadowColor: primaryColor.withOpacity(0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text("View My Reservation", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: TextButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const MainNavigation(initialIndex: 0)),
                        (route) => false,
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey[700],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text("Back to Home", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- Helper Widget for cleaner code ---
  Widget _buildIconRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}