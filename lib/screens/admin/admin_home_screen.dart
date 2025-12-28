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
        child: Column(
          children: [
            // Header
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
                      Text("Welcome back!", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  // FIXED BELL BUTTON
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
                  const Text("Overview", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF007E8F))),
                  const SizedBox(height: 20),

                  // Real-time Unit Statistics
                  StreamBuilder<QuerySnapshot>(
                    stream: _homestayService.streamUnits(),
                    builder: (context, unitSnap) {
                      return StreamBuilder<QuerySnapshot>(
                        stream: _bookingService.streamAllBookings(),
                        builder: (context, bookingSnap) {
                          int totalUnits = unitSnap.data?.docs.length ?? 0;
                          int bookedCount = bookingSnap.data?.docs.where((doc) {
                            final status = doc['status'] ?? '';
                            return status == 'Approved' || status == 'Pending';
                          }).length ?? 0;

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
                                  _buildStatCard("All Units", "$totalUnits", Colors.grey),
                                  const SizedBox(width: 15),
                                  _buildStatCard("Occupied Units", "0", Colors.red),
                                ],
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                  _buildRevenueSection(),

                  // MANAGE USERS BUTTON
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AdminManageUsersScreen()),
                        );
                      },
                      icon: const Icon(Icons.people_alt_outlined),
                      label: const Text("Manage All Users"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF007E8F),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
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
            Row(
              children: [
                Icon(Icons.circle, size: 10, color: dotColor),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            Text(count, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueSection() {
    return StreamBuilder<QuerySnapshot>(
      stream: _bookingService.streamAllBookings(),
      builder: (context, snapshot) {
        double totalRevenue = 0;
        if (snapshot.hasData) {
          for (var doc in snapshot.data!.docs) {
            if (doc['status'] == 'Approved') {
              totalRevenue += (doc['totalPrice'] ?? 0).toDouble();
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
              const Text("Revenue This Month", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(
                "RM ${totalRevenue.toStringAsFixed(2)}",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF007E8F)),
              ),
            ],
          ),
        );
      },
    );
  }
}