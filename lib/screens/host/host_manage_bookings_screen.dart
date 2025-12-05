import 'package:flutter/material.dart';

class HostManageBookingsScreen extends StatefulWidget {
  const HostManageBookingsScreen({super.key});

  @override
  State<HostManageBookingsScreen> createState() => _HostBookingsPageState();
}

class _HostBookingsPageState extends State<HostManageBookingsScreen> {
  int _selectedTab = 0; // 0: Pending, 1: Approved, 2: Rejected

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Booking Request", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            // Custom Tab Bar
            Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
              ),
              child: Row(
                children: [
                  _buildTabBtn("Pending", 0),
                  _buildTabBtn("Approved", 1),
                  _buildTabBtn("Rejected", 2),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Content
            Expanded(
              child: ListView(
                children: [
                  if (_selectedTab == 0) ...[
                    const Text("Pending Request", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    _buildBookingRequestCard("544333224", "Pending"),
                    _buildBookingRequestCard("22378965", "Pending"),
                  ] else if (_selectedTab == 1) ...[
                    const Text("Approved Request", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    _buildBookingRequestCard("354465655", "Approved"),
                  ] else ...[
                    const Text("Rejected Request", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    _buildBookingRequestCard("654656345", "Rejected"),
                  ]
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTabBtn(String label, int index) {
    bool isActive = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF007E8F) : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.grey,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookingRequestCard(String id, String status) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black26,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Booking ID: $id", style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text("Booking Date: April 26, 2025, 10:00 PM", style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            const SizedBox(height: 12),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network("https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=150", width: 70, height: 70, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [Icon(Icons.star, size: 16, color: Colors.amber), Text(" 4.0 (115 Reviews)", style: TextStyle(fontSize: 12))]),
                      SizedBox(height: 4),
                      Text("Homestay 1.0", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text("1st Floor", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007E8F),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: const Text("View Details"),
              ),
            )
          ],
        ),
      ),
    );
  }
}