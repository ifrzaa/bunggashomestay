import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
// For payment proof upload + convert
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
// Widget Import
import '/widgets/trip_filter_bottom_sheet.dart';
// Utils import
import '/utils/notification_helper.dart';
import '/utils/language_helper.dart'; // Import Language Helper
// Screen import
import 'booking_submitted_screen.dart';
// Service import
import '/services/booking_service.dart';

class RequestBookingScreen extends StatefulWidget {
  final Map<String, dynamic> room;
  final DateTime? initialCheckIn;
  final DateTime? initialCheckOut;
  final int? initialGuests;

  const RequestBookingScreen({super.key, required this.room,
    this.initialCheckIn,
    this.initialCheckOut,
    this.initialGuests, });

  @override
  State<RequestBookingScreen> createState() => _RequestBookingScreenState();
}

class _RequestBookingScreenState extends State<RequestBookingScreen> {
  // Checkin/Checkout variables
  DateTime? checkIn;
  DateTime? checkOut;
  int guests = 1;
  double serviceFee = 2.0;

  // Payment proof upload variables
  File? paymentImageFile; // for preview
  String? paymentProofBase64; // what we save to Firestore
  bool pickingPayment = false; // optional UX

  int get nights {
    if (checkIn == null || checkOut == null) return 0;
    return checkOut!.difference(checkIn!).inDays;
  }

  double get totalPrice {
    final price = (widget.room["pricePerNight"] ?? 0).toDouble();
    return (price * nights) + serviceFee;
  }

  @override
  void initState() {
    super.initState();
    // INITIALIZE WITH PASSED VALUES
    checkIn = widget.initialCheckIn;
    checkOut = widget.initialCheckOut;
    guests = widget.initialGuests ?? 1;
  }

  // Trip Modal
  void _openTripModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return TripFilterBottomSheet(
          initialCheckIn: checkIn,
          initialCheckOut: checkOut,
          initialAdults: guests > 0 ? guests : 1,
          initialChildren: 0,
          initialInfants: 0,
          onApply: (newCheckIn, newCheckOut, totalGuests) {
            setState(() {
              checkIn = newCheckIn;
              checkOut = newCheckOut;
              guests = totalGuests;
            });
          },
        );
      },
    );
  }

  void _showPaymentQrModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows the sheet to be tall
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85, // 85% of screen height
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // --- Drag Handle ---
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    children: [
                      // --- Bank Details ---
                      const Text(
                        "CIMB",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "7638474657",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Bunggas Homestay",
                        style: TextStyle(fontSize: 16, color: Colors.black87),
                      ),

                      const SizedBox(height: 30),

                      // --- DuitNow/QR Image Section ---
                      // This is the image you added (qr_code.jpg)
                      Image.asset(
                        'assets/images/qr_code.jpg',
                        // Removed fixed height so it can expand naturally,
                        // or you can set a specific height/width if needed.
                        width: double.infinity,
                        fit: BoxFit.contain,
                      ),

                      // The "QR Code Card" container that was here is now removed.
                    ],
                  ),
                ),
              ),

              // --- Done Button ---
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF007E8F), // Your App Teal
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Done",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom), // Safe area
            ],
          ),
        );
      },
    );
  }

  // Payment upload function
  Future<void> _pickPaymentProof() async {
    try {
      setState(() => pickingPayment = true);

      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 55, // compress so it fits Firestore
      );

      if (picked == null) return;

      final file = File(picked.path);
      final bytes = await file.readAsBytes();
      final base64Str = base64Encode(bytes);

      // simple safety check (Firestore doc limit ~1MB)
      if (base64Str.length > 800000) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(languageLogic.translate('image_too_large'))), // Localized
        );
        return;
      }

      setState(() {
        paymentImageFile = file;
        paymentProofBase64 = base64Str;
      });
    } finally {
      if (mounted) setState(() => pickingPayment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Wrap in ListenableBuilder for translations
    return ListenableBuilder(
      listenable: languageLogic,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA), // Light grey background
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.black),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            title: Text(
              languageLogic.translate('request_booking'), // Localized
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            centerTitle: false,
            titleSpacing: 0,
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // 1. Property Card
                      _buildPropertyCard(),
                      const SizedBox(height: 20),

                      // 2. Your Booking Section
                      _buildSectionContainer(
                        title: languageLogic.translate('your_booking'), // Localized
                        child: Column(
                          children: [
                            _buildBookingRow(
                              languageLogic.translate('check_in'), // Localized
                              checkIn == null
                                  ? languageLogic.translate('select_date') // Localized
                                  : "${checkIn!.day}/${checkIn!.month}/${checkIn!.year}",
                              showChange: true,
                              onTap: _openTripModal,
                            ),

                            const SizedBox(height: 16),

                            _buildBookingRow(
                              languageLogic.translate('check_out'), // Localized
                              checkOut == null
                                  ? languageLogic.translate('select_date') // Localized
                                  : "${checkOut!.day}/${checkOut!.month}/${checkOut!.year}",
                              showChange: true,
                              onTap: _openTripModal,
                            ),

                            const SizedBox(height: 16),

                            _buildBookingRow(
                              languageLogic.translate('guest_simple'), // Localized "Guest"
                              "$guests ${languageLogic.translate('guests_label')}", // "guests"
                              showChange: true,
                              onTap: _openTripModal,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 3. Price Details Section
                      _buildSectionContainer(
                        title: languageLogic.translate('price_details'), // Localized
                        child: Column(
                          children: [
                            _buildPriceRow(
                              languageLogic.translate('price_label'), // "Price"
                              "RM${widget.room["pricePerNight"]} x $nights ${languageLogic.translate('night_label')}", // "night"
                            ),

                            _buildPriceRow(
                                languageLogic.translate('service_fee'), // Localized
                                "RM$serviceFee"
                            ),

                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12.0),
                              child: Divider(),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  languageLogic.translate('total_price'), // Localized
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
                      const SizedBox(height: 20),

                      // 4. Payment / Upload Section
                      _buildSectionContainer(
                        title: languageLogic.translate('payment'), // Localized
                        trailing: GestureDetector(
                          onTap: () {
                            _showPaymentQrModal(context);
                          },
                          child: Text(
                            languageLogic.translate('show_qr'), // Localized "Show QR" or "Show QR/Bank Details"
                            style: const TextStyle(
                              decoration: TextDecoration.underline,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF007E8F), // Changed to Teal to indicate it's clickable
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: 10),
                            Text(
                              languageLogic.translate('upload_proof'), // Localized
                              style: const TextStyle(color: Colors.grey, fontSize: 13),
                            ),
                            const SizedBox(height: 16),
                            GestureDetector(
                              onTap: pickingPayment ? null : _pickPaymentProof,
                              child: Container(
                                height: 150,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF9F9F9),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: pickingPayment
                                    ? const Center(child: CircularProgressIndicator())
                                    : (paymentImageFile == null)
                                    ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade300,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.image, color: Colors.white, size: 24),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      languageLogic.translate('select_file'), // Localized
                                      style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                                    ),
                                  ],
                                )
                                    : ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.file(
                                    paymentImageFile!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // 5. Bottom Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(languageLogic.translate('total_amount'), // Localized
                              style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          Text("RM${totalPrice.toStringAsFixed(0)}",
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: _submitBooking,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF007E8F), // Teal color
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                        ),
                        child: Text(
                          languageLogic.translate('submit_booking'), // Localized
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Functions ---
  Future<void> _submitBooking() async {
    final BookingService _bookingService = BookingService();

    if (checkIn == null || checkOut == null || nights == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(languageLogic.translate('please_select_dates'))), // Localized
      );
      return;
    }

    if (paymentProofBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(languageLogic.translate('please_upload_proof'))), // Localized
      );
      return;
    }

    try {
      await _bookingService.createBooking(
        room: widget.room,
        checkIn: checkIn!,
        checkOut: checkOut!,
        nights: nights,
        guests: guests,
        serviceFee: serviceFee,
        totalPrice: totalPrice,
        paymentProofBase64: paymentProofBase64!,
      );

      final currentUser = FirebaseAuth.instance.currentUser!;

      // A. Notify Guest (You)
      await sendNotification(
          userId: currentUser.uid,
          title: "Booking Submitted",
          body: "Request for ${widget.room['title']} is pending host approval.",
          type: "booking",
          imageUrl: widget.room['imageUrl']);

      // B. Notify Host
      String hostId = widget.room['hostId'] ?? widget.room['ownerId'] ?? '';
      if (hostId.isNotEmpty) {
        await sendNotification(
            userId: hostId,
            title: "New Booking Request",
            body: "Guest ${currentUser.displayName ?? ''} wants to book ${widget.room['title']}.",
            type: "offer",
            imageUrl: widget.room['imageUrl']);
      }

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => BookingSubmittedScreen(
              bookingData: {
                'unitTitle': widget.room['title'],
                'unitFloor': widget.room['floor'],
                'unitBedroom': widget.room['bedroom'],
                'checkIn': checkIn,
                'checkOut': checkOut,
                'guests': guests,
              },
            )),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(languageLogic.translate('booking_submitted'))), // Localized
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${languageLogic.translate('booking_failed')}: $e")), // Localized
      );
    }
  }

  // --- Widgets ---
  Widget _buildPropertyCard() {
    final title = widget.room["title"] ?? languageLogic.translate('untitled_unit'); // Localized
    final location = widget.room["floor"] ?? languageLogic.translate('no_location'); // Localized
    final price = widget.room["pricePerNight"] ?? 0;
    final img = widget.room["imageUrl"] ?? "";

    final bedrooms = widget.room["bedroom"] ?? "-";
    final bath = widget.room["bath"] ?? "-";
    final size = widget.room["sqroot"] ?? "-";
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
            child: Image.network(
              img,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(location, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildIconText(Icons.bed, "$bedrooms ${languageLogic.translate('room_label')}"), // Localized
                    const SizedBox(width: 10),
                    _buildIconText(Icons.bathtub_outlined, "$bath ${languageLogic.translate('bath_label')}"), // Localized
                    const SizedBox(width: 10),
                    _buildIconText(Icons.home_outlined, "$size m²"),
                  ],
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "RM$price",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
                      ),
                      TextSpan(
                        text: languageLogic.translate('per_night'), // Localized
                        style: const TextStyle(color: Colors.grey, fontSize: 11),
                      ),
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

  Widget _buildSectionContainer({required String title, required Widget child, Widget? trailing}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildBookingRow(
      String label,
      String value, {
        bool showChange = false,
        VoidCallback? onTap,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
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
            if (showChange)
              GestureDetector(
                onTap: onTap,
                child: Text(
                  languageLogic.translate('change'), // Localized
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
          ],
        ),
      ),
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