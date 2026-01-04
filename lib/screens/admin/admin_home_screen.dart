import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/booking_service.dart';
import '../../services/homestay_service.dart';
import 'admin_manage_users_screen.dart';
import 'admin_notification_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final BookingService _bookingService = BookingService();
  final HomestayService _homestayService = HomestayService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        // The padding here helps the overall layout flow
        child: Column(
          children: [
            // --- HEADER SECTION ---
            Container(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
              decoration: const BoxDecoration(
                color: Color(0xFF007E8F),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Hey Admin 👋", style: TextStyle(color: Colors.white70)),
                      SizedBox(height: 5),
                      Text("Welcome back!",
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: Colors.white, size: 28),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AdminNotificationScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Overview",
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF007E8F))),
                  const SizedBox(height: 20),

                  // --- UNIT STATISTICS CARDS ---
                  _buildUnitStatsSection(),

                  const SizedBox(height: 20),

                  // --- REVENUE SECTION (MONTHLY SYNC) ---
                  _buildRevenueSection(),

                  const SizedBox(height: 25),

                  // --- MANAGE USERS BUTTON ---
                  _buildManageUsersButton(context),

                  // --- SCROLL FIX ---
                  // Extra space so the Manage Users button sits above the Navigation Bar
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Logic to calculate Unit Statuses
  Widget _buildUnitStatsSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _homestayService.streamUnits(),
      builder: (context, unitSnap) {
        return StreamBuilder<QuerySnapshot>(
          stream: _bookingService.streamAllBookings(),
          builder: (context, bookingSnap) {
            int totalUnits = unitSnap.data?.docs.length ?? 0;

            // Get current date (without time for accurate comparison)
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);

            int bookedCount = 0;
            int occupiedCount = 0;

            if (bookingSnap.hasData) {
              for (var doc in bookingSnap.data!.docs) {
                final data = doc.data() as Map<String, dynamic>;
                final status = (data['status'] ?? '').toString().toLowerCase();

                // Skip cancelled/rejected bookings
                if (status == 'cancelled' || status == 'rejected') continue;

                // Get check-in and check-out dates
                final checkInTimestamp = data['checkIn'] as Timestamp?;
                final checkOutTimestamp = data['checkOut'] as Timestamp?;

                if (checkInTimestamp == null || checkOutTimestamp == null) continue;

                final checkIn = checkInTimestamp.toDate();
                final checkOut = checkOutTimestamp.toDate();

                // Normalize dates (remove time component)
                final checkInDate = DateTime(checkIn.year, checkIn.month, checkIn.day);
                final checkOutDate = DateTime(checkOut.year, checkOut.month, checkOut.day);

                // COUNT OCCUPIED: Status is Approved AND today is between check-in and check-out
                if (status == 'approved' &&
                    (today.isAtSameMomentAs(checkInDate) || today.isAfter(checkInDate)) &&
                    today.isBefore(checkOutDate)) {
                  occupiedCount++;
                }

                // COUNT BOOKED: Approved or Pending (future bookings included)
                if (status == 'approved' || status == 'pending') {
                  bookedCount++;
                }
              }
            }

            int availableUnits = (totalUnits - bookedCount).clamp(0, totalUnits);

            return Column(
              children: [
                Row(
                  children: [
                    _buildStatCard("Available Units", "$availableUnits", Colors.green),
                    const SizedBox(width: 15),
                    _buildStatCard("Booked Units", "$bookedCount", Colors.orange),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    _buildStatCard("Total Units", "$totalUnits", Colors.blueGrey),
                    const SizedBox(width: 15),
                    _buildStatCard("Occupied", "$occupiedCount", Colors.red), // ✅ NOW DYNAMIC
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- REVENUE CALCULATION METHOD ---
  Widget _buildRevenueSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _bookingService.streamAllBookings(),
      builder: (context, snapshot) {
        double totalRevenue = 0;
        int foundThisMonth = 0;
        DateTime now = DateTime.now();

        if (snapshot.hasData) {
          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;

            // 1. Universal Date Check
            var rawDate = data['bookingDate'] ?? data['date'] ?? data['createdAt'];
            var status = (data['status'] ?? '').toString().toLowerCase();

            // 2. Filter for Current Month and Year (Jan 2026)
            if (rawDate != null && rawDate is Timestamp && status != 'cancelled') {
              DateTime bookingDate = rawDate.toDate();

              if (bookingDate.month == now.month && bookingDate.year == now.year) {
                foundThisMonth++;

                // 3. Type-Safe Price Summing
                var rawPrice = data['totalPrice'] ?? data['price'] ?? 0;
                if (rawPrice is String) {
                  totalRevenue += double.tryParse(rawPrice) ?? 0.0;
                } else if (rawPrice is num) {
                  totalRevenue += rawPrice.toDouble();
                }
              }
            }
          }
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Revenue This Month",
                      style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  Text("$foundThisMonth Bookings", style: const TextStyle(color: Colors.grey, fontSize: 10)),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                "RM ${totalRevenue.toStringAsFixed(2)}",
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF007E8F)),
              ),
              if (foundThisMonth == 0)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text("No bookings yet for this month.",
                      style: TextStyle(color: Colors.redAccent, fontSize: 10)),
                ),
            ],
          ),
        );
      },
    );
  }

  // Stat Card UI Helper
  Widget _buildStatCard(String title, String count, Color color) {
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
            Row(
              children: [
                Icon(Icons.circle, size: 8, color: color),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
            const SizedBox(height: 10),
            Text(count, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // Manage Users Button UI Helper
  Widget _buildManageUsersButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AdminManageUsersScreen()),
          );
        },
        icon: const Icon(Icons.people_outline, color: Colors.white),
        label: const Text("Manage All Users", style: TextStyle(color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF007E8F),
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }
}
