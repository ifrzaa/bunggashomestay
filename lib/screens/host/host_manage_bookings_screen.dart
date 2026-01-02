import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class HostManageBookingsScreen extends StatefulWidget {
  const HostManageBookingsScreen({super.key});

  @override
  State<HostManageBookingsScreen> createState() =>
      _HostManageBookingsScreenState();
}

class _HostManageBookingsScreenState extends State<HostManageBookingsScreen> {
  int _selectedTab = 0;
  final Color primaryTeal = const Color(0xFF008080);

  @override
  Widget build(BuildContext context) {
    // 1. Determine filter status (Tab selection)
    String filterStatus = _selectedTab == 0
        ? "Pending"
        : _selectedTab == 1
        ? "Approved"
        : "Rejected";
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text("Please login first")));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
          title: const Text("Booking Request",
              style:
              TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.white),
      body: Column(
        children: [
          // TAB SELECTOR
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.grey.shade200)),
              child: Row(
                children: [
                  _tab("Pending", 0),
                  _tab("Approved", 1),
                  _tab("Rejected", 2)
                ],
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              // 2. QUERY FIX: Filter by hostId AND status
                stream: FirebaseFirestore.instance
                    .collection('bookings')
                    .where('hostId',
                    isEqualTo: user.uid) // Only show bookings for this host
                    .where('status', isEqualTo: filterStatus)
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                        child: Text("No $filterStatus requests",
                            style: TextStyle(color: Colors.grey[600])));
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
                }),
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
              borderRadius: BorderRadius.circular(25)),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                  color: active ? Colors.white : Colors.grey,
                  fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildBookingCard(String id, Map<String, dynamic> data) {
    String title = data['unitTitle'] ?? "Untitled Unit";
    String image = data['unitImage'] ?? "";
    String floor = data['unitFloor'] ?? "Ground Floor";
    String displayId = data['bookingIdDisplay'] ?? id.substring(0, 8);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: Colors.grey.shade100)),
      margin: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Booking ID: $displayId",
                style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: Colors.grey)),
            const SizedBox(height: 10),
            Row(
              children: [
                ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: image.isNotEmpty
                        ? Image.network(image,
                        width: 80, height: 80, fit: BoxFit.cover)
                        : Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey[200],
                        child: const Icon(Icons.image))),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined,
                              size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(floor,
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.grey)),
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
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10))),
                onPressed: () => _showDetailSheet(id, data),
                child: const Text("View Details",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  void _showDetailSheet(String docId, Map<String, dynamic> data) {
    Timestamp? checkInTs = data['checkIn'];
    Timestamp? checkOutTs = data['checkOut'];

    // Formatting Dates
    String checkInStr = checkInTs != null
        ? DateFormat('dd MMM yyyy').format(checkInTs.toDate())
        : "N/A";
    String checkOutStr = checkOutTs != null
        ? DateFormat('dd MMM yyyy').format(checkOutTs.toDate())
        : "N/A";

    // Guest Info Fallback
    String guestName = data['guestName'] ?? data['customerEmail'] ?? "Guest";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        expand: false,
        builder: (context, scroll) => SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                  child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 20),
              const Text("Booking Request Details",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),

              const Text("Guest Details",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 10),
              _row("Name", guestName),
              _row("Contact", data['guestPhone'] ?? "Not provided"),
              _row("Email", data['customerEmail'] ?? "N/A"),

              const Divider(height: 40),

              const Text("Booking Details",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 10),
              _row("Check-in", checkInStr),
              _row("Check-out", checkOutStr),
              _row("Guest", "${data['guests'] ?? 1} guest(s)"),

              const Divider(height: 40),

              const Text("Payment Proof",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 10),

              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: data['paymentProofUrl'] != null
                    ? Image.network(data['paymentProofUrl'],
                    width: double.infinity, fit: BoxFit.contain)
                    : Container(
                    height: 100,
                    width: double.infinity,
                    color: Colors.grey[50],
                    child: const Icon(Icons.receipt_long,
                        color: Colors.grey)),
              ),

              const SizedBox(height: 40),

              // ACTION BUTTONS
              if (data['status'] == "Pending")
                Row(
                  children: [
                    Expanded(
                        child: SizedBox(
                            height: 50,
                            child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(10))),
                                // UPDATED: Pass imageUrl
                                onPressed: () => _update(
                                  docId,
                                  "Rejected",
                                  data['userId'] ?? "",
                                  data['unitTitle'] ?? "Unit",
                                  data['unitImage'] ?? "", // Pass image
                                ),
                                child: const Text("Reject",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold))))),
                    const SizedBox(width: 15),
                    Expanded(
                        child: SizedBox(
                            height: 50,
                            child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryTeal,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(10))),
                                // UPDATED: Pass imageUrl
                                onPressed: () => _update(
                                  docId,
                                  "Approved",
                                  data['userId'] ?? "",
                                  data['unitTitle'] ?? "Unit",
                                  data['unitImage'] ?? "", // Pass image
                                ),
                                child: const Text("Approve",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold))))),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10))),
                    onPressed: null,
                    child: Text(data['status'],
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // UPDATED: Added imageUrl parameter
  Future<void> _update(String id, String status, String guestId,
      String unitTitle, String imageUrl) async {
    try {
      // 1. Update Booking Status
      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(id)
          .update({'status': status});

      // 2. Send Notification to Guest
      if (guestId.isNotEmpty) {
        String title = status == "Approved"
            ? "Booking Approved! 🎉"
            : "Booking Rejected 😔";
        String body = status == "Approved"
            ? "Your request for $unitTitle has been approved by the host."
            : "Sorry, your request for $unitTitle was rejected.";

        await FirebaseFirestore.instance
            .collection('users')
            .doc(guestId)
            .collection('notifications')
            .add({
          'title': title,
          'body': body,
          'timestamp': FieldValue.serverTimestamp(),
          'read': false,
          'type': 'booking_update',
          'imageUrl': imageUrl, // Added image URL
        });
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
    }
  }

  Widget _row(String l, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(l, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(v,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))
      ]));
}