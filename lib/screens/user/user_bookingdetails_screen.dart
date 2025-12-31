import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
// Import your service
import '/services/booking_service.dart';
import '/services/pdf_invoice_service.dart';
// Utils import
import '/utils/language_helper.dart'; // Import Language Helper

class BookingDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> booking;

  BookingDetailsScreen({super.key, required this.booking});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  late String _currentStatus;
  bool _isLoading = false;
  final BookingService _bookingService = BookingService();
  final PdfInvoiceService _pdfService = PdfInvoiceService();

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.booking['status'] ?? 'Pending';
  }

  Future<void> _handleCancellation() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageLogic.translate('cancel_dialog_title')), // Localized
        content: Text(languageLogic.translate('cancel_dialog_desc')), // Localized
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(languageLogic.translate('keep_booking')), // Localized
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(languageLogic.translate('confirm_cancel')), // Localized
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      // Ensure 'docId' is passed from the previous screen
      await _bookingService.updateBookingStatus(widget.booking['docId'], 'Cancelled');

      if (mounted) {
        setState(() {
          _currentStatus = 'Cancelled';
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(languageLogic.translate('booking_cancelled_msg'))), // Localized
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${languageLogic.translate('cancel_failed_msg')}: $e")), // Localized
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Extract Data
    final title = widget.booking['unitTitle'] ?? 'Homestay';
    final image = widget.booking['unitImage'] ?? '';
    final floor = widget.booking['unitFloor'] ?? '-';
    final bedroom = widget.booking['unitBedroom'] ?? '-';
    final bath = widget.booking['unitBath'] ?? '-';
    final size = widget.booking['unitSize'] ?? '-';
    final String displayId = widget.booking['bookingIdDisplay'] ?? 'Unknown';

    // 2. Date Formatting & Upcoming Check
    final DateTime checkIn = (widget.booking['checkIn'] as Timestamp).toDate();
    final DateTime checkOut = (widget.booking['checkOut'] as Timestamp).toDate();
    final String checkInStr = DateFormat('dd MMM yyyy').format(checkIn);
    final String checkOutStr = DateFormat('dd MMM yyyy').format(checkOut);

    // Check if the booking is in the future
    final bool isUpcoming = checkIn.isAfter(DateTime.now().subtract(const Duration(days: 1)));

    // 3. Price & Guests
    final int guests = widget.booking['guests'] ?? 1;
    final int nights = widget.booking['nights'] ?? 1;
    final double pricePerNight = (widget.booking['pricePerNight'] ?? 0).toDouble();
    final double serviceFee = (widget.booking['serviceFee'] ?? 0).toDouble();
    final double totalPrice = (widget.booking['totalPrice'] ?? 0).toDouble();

    // Wrap in ListenableBuilder for instant language updates
    return ListenableBuilder(
      listenable: languageLogic,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              languageLogic.translate('booking_details'), // Localized
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            centerTitle: false,
            titleSpacing: 0,
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                  child: Column(
                    children: [
                      // 1. Property Summary
                      _buildPropertyCard(title, image, floor, bedroom, bath, size, pricePerNight),
                      const SizedBox(height: 16),

                      // 2. Status Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.bold),
                            children: [
                              TextSpan(text: "${languageLogic.translate('status')}: "), // Localized
                              TextSpan(
                                text: _currentStatus, // Status values (Approved/Pending) are usually kept in English or need a separate mapper
                                style: TextStyle(
                                  color: _currentStatus == 'Approved'
                                      ? Colors.green
                                      : _currentStatus == 'Rejected' || _currentStatus == 'Cancelled'
                                      ? Colors.red
                                      : Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 3. Your Booking Details
                      _buildSectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${languageLogic.translate('your_booking')}: $displayId", // Localized
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 16),
                            const Divider(height: 1, color: Color(0xFFEEEEEE)),
                            const SizedBox(height: 16),
                            _buildChangeRow(languageLogic.translate('check_in'), checkInStr),
                            const SizedBox(height: 16),
                            _buildChangeRow(languageLogic.translate('check_out'), checkOutStr),
                            const SizedBox(height: 16),
                            _buildChangeRow(
                              languageLogic.translate('guest_simple'), // Localized "Guest"
                              "$guests ${languageLogic.translate('guests_label')}", // "guests"
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 4. Price Details
                      _buildSectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              languageLogic.translate('price_details'), // Localized
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 16),
                            const Divider(height: 1, color: Color(0xFFEEEEEE)),
                            const SizedBox(height: 16),
                            _buildPriceRow(
                              languageLogic.translate('price_label'), // "Price"
                              "RM${pricePerNight.toStringAsFixed(0)} x $nights ${languageLogic.translate('night_label')}",
                            ),
                            const SizedBox(height: 12),
                            _buildPriceRow(
                              languageLogic.translate('service_fee'),
                              "RM${serviceFee.toStringAsFixed(2)}",
                            ),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 12.0), child: Divider()),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  languageLogic.translate('total_price'),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                Text(
                                  "RM${totalPrice.toStringAsFixed(0)}",
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // 5. CANCEL BUTTON SECTION
                      if (isUpcoming && _currentStatus != 'Cancelled' && _currentStatus != 'Completed' &&
                _currentStatus != 'Rejected')  ...[
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _isLoading ? null : _handleCancellation,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Colors.red),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              foregroundColor: Colors.red,
                            ),
                            child: _isLoading
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.red))
                                : Text(
                              languageLogic.translate('cancel_booking'), // Localized
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),

              // 6. DOWNLOAD INVOICE BUTTON
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(color: Colors.white),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(languageLogic.translate('generating_invoice'))), // Localized
                      );

                      try {
                        await _pdfService.generateInvoice(widget.booking);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("${languageLogic.translate('invoice_error')}: $e")), // Localized
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF007E8F),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: Text(
                      languageLogic.translate('download_invoice'), // Localized
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Widgets ---
  Widget _buildPropertyCard(String title, String imageUrl, String floor, dynamic bedroom, dynamic bath, dynamic size, double price) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: imageUrl.isNotEmpty
                ? Image.network(imageUrl, width: 100, height: 100, fit: BoxFit.cover)
                : Container(width: 100, height: 100, color: Colors.grey),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(floor.toString(), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildIconText(Icons.bed, "$bedroom ${languageLogic.translate('room_label')}"),
                    const SizedBox(width: 10),
                    _buildIconText(Icons.bathtub_outlined, "$bath ${languageLogic.translate('bath_label')}"),
                    const SizedBox(width: 10),
                    _buildIconText(Icons.home_outlined, "$size m²"),
                  ],
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(text: "RM${price.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
                      TextSpan(text: languageLogic.translate('per_night'), style: const TextStyle(color: Colors.grey, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: child,
    );
  }

  Widget _buildChangeRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.black87, fontSize: 14)),
        Text(value, style: const TextStyle(color: Colors.grey, fontSize: 14)),
      ],
    );
  }

  Widget _buildIconText(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 12, color: Colors.grey),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}