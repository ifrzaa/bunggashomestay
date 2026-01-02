import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../../services/booking_service.dart';
import '../../services/pdf_invoice_service.dart';

class AdminReportScreen extends StatefulWidget {
  const AdminReportScreen({super.key});

  @override
  State<AdminReportScreen> createState() => _AdminReportScreenState();
}

class _AdminReportScreenState extends State<AdminReportScreen> {
  final BookingService _bookingService = BookingService();
  final PdfInvoiceService _pdfService = PdfInvoiceService();

  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;

  final List<String> months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Report", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _bookingService.streamAllBookings(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Error loading data"));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          double totalRevenue = 0;
          Map<String, double> customerSpending = {};
          List<DocumentSnapshot> monthlyBookings = [];

          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            var rawDate = data['bookingDate'] ?? data['createdAt'] ?? data['date'];
            var status = (data['status'] ?? '').toString().toLowerCase();

            if (rawDate != null && rawDate is Timestamp && status != 'cancelled') {
              DateTime dt = rawDate.toDate();
              if (dt.month == selectedMonth && dt.year == selectedYear) {
                // Type-safe revenue calculation
                var price = data['totalPrice'] ?? data['price'] ?? 0;
                double val = price is String ? (double.tryParse(price) ?? 0) : (price as num).toDouble();
                totalRevenue += val;

                // Track Top Customer
                String email = data['customerEmail'] ?? data['email'] ?? "Unknown";
                customerSpending[email] = (customerSpending[email] ?? 0) + val;
                monthlyBookings.add(doc);
              }
            }
          }

          // Determine Top Customer
          var sortedCustomers = customerSpending.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          String topEmail = sortedCustomers.isNotEmpty ? sortedCustomers.first.key : "No Data";
          double topAmount = sortedCustomers.isNotEmpty ? sortedCustomers.first.value : 0;

          // Latest Bookings sorting (descending)
          monthlyBookings.sort((a, b) {
            final dataA = a.data() as Map<String, dynamic>;
            final dataB = b.data() as Map<String, dynamic>;
            Timestamp tA = dataA['bookingDate'] ?? dataA['createdAt'] ?? Timestamp.fromMillisecondsSinceEpoch(0);
            Timestamp tB = dataB['bookingDate'] ?? dataB['createdAt'] ?? Timestamp.fromMillisecondsSinceEpoch(0);
            return tB.compareTo(tA);
          });

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFilters(),
                const SizedBox(height: 20),
                _buildRevenueCard(totalRevenue, monthlyBookings.length),
                const SizedBox(height: 15),
                // Monthly PDF Summary Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    onPressed: () => _pdfService.generateMonthlySummary(
                      monthYear: "${months[selectedMonth - 1]} $selectedYear",
                      totalRevenue: totalRevenue,
                      topCustomer: topEmail,
                      bookings: monthlyBookings,
                    ),
                    icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                    label: const Text("Generate Monthly PDF Report", style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 25),
                const Text("Insights", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _buildStatTile("Top Customer", topEmail, "Spent: RM ${topAmount.toStringAsFixed(2)}", Icons.stars, Colors.orange),
                const SizedBox(height: 10),
                _buildStatTile("Latest Booking", monthlyBookings.isNotEmpty ? (monthlyBookings.first.data() as Map<String, dynamic>)['unitTitle'] ?? "Unit" : "None",
                    monthlyBookings.isNotEmpty ? "By ${(monthlyBookings.first.data() as Map<String, dynamic>)['customerEmail']}" : "No data", Icons.history, Colors.blue),
                const SizedBox(height: 30),
                const Text("Activity Log", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                _buildBookingList(monthlyBookings),
                const SizedBox(height: 120),
              ],
            ),
          );
        },
      ),
    );
  }

  // Filter UI widgets (Month and Year)
  Widget _buildFilters() {
    return Row(
      children: [
        Expanded(child: Container(padding: const EdgeInsets.symmetric(horizontal: 10), decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
            child: DropdownButton<int>(value: selectedMonth, isExpanded: true, underline: const SizedBox(), items: List.generate(12, (i) => DropdownMenuItem(value: i + 1, child: Text(months[i]))), onChanged: (v) => setState(() => selectedMonth = v!)))),
        const SizedBox(width: 15),
        Expanded(child: Container(padding: const EdgeInsets.symmetric(horizontal: 10), decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
            child: DropdownButton<int>(value: selectedYear, isExpanded: true, underline: const SizedBox(), items: [2025, 2026].map((y) => DropdownMenuItem(value: y, child: Text("$y"))).toList(), onChanged: (v) => setState(() => selectedYear = v!)))),
      ],
    );
  }

  Widget _buildRevenueCard(double revenue, int count) {
    return Container(width: double.infinity, padding: const EdgeInsets.all(25), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF007E8F), Color(0xFF005F6B)]), borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("MONTHLY REVENUE", style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text("RM ${revenue.toStringAsFixed(2)}", style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold)),
        const Divider(color: Colors.white24, height: 30),
        Text("$count Successful Bookings", style: const TextStyle(color: Colors.white, fontSize: 14)),
      ]),
    );
  }

  Widget _buildStatTile(String title, String value, String sub, IconData icon, Color color) {
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.black.withOpacity(0.05))),
      child: Row(children: [
        CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color, size: 22)),
        const SizedBox(width: 15),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), overflow: TextOverflow.ellipsis),
          Text(sub, style: const TextStyle(color: Colors.black54, fontSize: 11)),
        ])),
      ]),
    );
  }

  Widget _buildBookingList(List<DocumentSnapshot> docs) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final data = docs[index].data() as Map<String, dynamic>;
        return Card(
          elevation: 0, margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.black.withOpacity(0.05))),
          child: ListTile(
            leading: const Icon(Icons.receipt_long, color: Color(0xFF007E8F)),
            title: Text(data['unitTitle'] ?? "Unit", style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(data['customerEmail'] ?? ""),
            trailing: IconButton(icon: const Icon(Icons.picture_as_pdf, color: Colors.redAccent), onPressed: () => _pdfService.generateInvoice(data)),
          ),
        );
      },
    );
  }
}
