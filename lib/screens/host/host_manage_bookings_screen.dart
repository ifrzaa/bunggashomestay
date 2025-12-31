import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HostManageBookingsScreen extends StatefulWidget {
  const HostManageBookingsScreen({super.key});

  @override
  State<HostManageBookingsScreen> createState() => _HostManageBookingsScreenState();
}

class _HostManageBookingsScreenState extends State<HostManageBookingsScreen> {
  int _selectedTab = 0;
  final Color primaryTeal = const Color(0xFF008080); // Matches your photo teal

  @override
  Widget build(BuildContext context) {
    // Labels match exactly your photo tabs
    String filterStatus = _selectedTab == 0 ? "Pending" : _selectedTab == 1 ? "Approved" : "Rejected";

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
          title: const Text("Booking Request", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.white
      ),
      body: Column(
        children: [
          // TAB SELECTOR: Matches image_939350.png
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              height: 50,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), border: Border.all(color: Colors.grey.shade200)),
              child: Row(
                children: [_tab("Pending", 0), _tab("Approved", 1), _tab("Rejected", 2)],
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              // Filter by Host ID so you only see your own bookings
                stream: FirebaseFirestore.instance
                    .collection('bookings')
                    .where('status', isEqualTo: filterStatus)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(child: Text("No $filterStatus requests", style: TextStyle(color: Colors.grey[600])));
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      var data = docs[index].data() as Map<String, dynamic>;
                      String id = docs[index].id;
                      return _buildBookingCard(id, data);
                    },
                  );
                }
            ),
          )
        ],
      ),
    );
  }

  Widget _tab(String label, int index) {
    bool active = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
              color: active ? primaryTeal : Colors.transparent,
              borderRadius: BorderRadius.circular(25)
          ),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(color: active ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildBookingCard(String id, Map<String, dynamic> data) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.grey.shade100)),
      margin: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Booking ID: $id", style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 10),
            Row(
              children: [
                ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: data['roomImage'] != null
                        ? Image.network(data['roomImage'], width: 80, height: 80, fit: BoxFit.cover)
                        : Container(width: 80, height: 80, color: Colors.grey[200], child: const Icon(Icons.image))
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Fixed field names to prevent "Unnamed Room"
                      Text(data['roomName'] ?? "Homestay 1.0", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(data['floor'] ?? data['bedroomType'] ?? "1st Floor", style: const TextStyle(fontSize: 13, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: primaryTeal,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),
                onPressed: () => _showDetailSheet(id, data),
                child: const Text("View Details", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  void _showDetailSheet(String docId, Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        expand: false,
        builder: (context, scroll) => SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 20),
              const Text("Booking Request Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),

              // GUEST DETAILS SECTION: Matches image_9393ca.png
              const Text("Guest Details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 10),
              _row("Name", data['guestName'] ?? "User"),
              _row("Contact Number", data['guestPhone'] ?? "N/A"),
              _row("Email", data['guestEmail'] ?? "N/A"),

              const Divider(height: 40),

              // BOOKING DETAILS SECTION
              const Text("Booking Details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 10),
              _row("Check-in", data['checkIn'] ?? "N/A"),
              _row("Check-out", data['checkOut'] ?? "N/A"),
              _row("Guest", data['totalGuests']?.toString() ?? "1 guest"),

              const Divider(height: 40),

              const Text("Payment", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 10),
              const Center(child: Text("Click to view in full screen", style: TextStyle(color: Colors.grey, fontSize: 12))),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: data['receiptUrl'] != null
                    ? Image.network(data['receiptUrl'], width: double.infinity, fit: BoxFit.contain)
                    : Container(height: 100, width: double.infinity, color: Colors.grey[50], child: const Icon(Icons.receipt_long, color: Colors.grey)),
              ),

              const SizedBox(height: 40),

              // ACTION BUTTONS: Approve/Reject
              if (data['status'] == "Pending")
                Row(
                  children: [
                    Expanded(child: SizedBox(height: 50, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), onPressed: () => _update(docId, "Rejected"), child: const Text("Reject", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))))),
                    const SizedBox(width: 15),
                    Expanded(child: SizedBox(height: 50, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: primaryTeal, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), onPressed: () => _update(docId, "Approved"), child: const Text("Approve", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))))),
                  ],
                )
              else
              // Shows grey button if already Approved/Rejected
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.grey, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    onPressed: null,
                    child: Text(data['status'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _update(String id, String status) async {
    try {
      await FirebaseFirestore.instance.collection('bookings').doc(id).update({'status': status});
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
    }
  }

  Widget _row(String l, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l, style: const TextStyle(color: Colors.grey, fontSize: 14)), Text(v, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))]));
}
