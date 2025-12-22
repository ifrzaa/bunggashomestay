import 'package:flutter/material.dart';
//For payment proof upload + convert
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
//Widget Import
import '/widgets/trip_filter_bottom_sheet.dart';
//Screen import
import 'booking_submitted_screen.dart';
//Service import
import '/services/booking_service.dart';


class RequestBookingScreen extends StatefulWidget {
  final Map<String, dynamic> room;

  const RequestBookingScreen({super.key, required this.room});

  @override
  State<RequestBookingScreen> createState() => _RequestBookingScreenState();
}
class _RequestBookingScreenState extends State<RequestBookingScreen> {
  //Checkin/Checkout variables
  DateTime? checkIn;
  DateTime? checkOut;
  int guests = 1;
  double serviceFee = 2.0;

  //Payment proof upload variables
  File? paymentImageFile;      // for preview
  String? paymentProofBase64;  // what we save to Firestore
  bool pickingPayment = false; // optional UX

  int get nights {
    if (checkIn == null || checkOut == null) return 0;
    return checkOut!.difference(checkIn!).inDays;
  }

  double get totalPrice {
    final price = (widget.room["pricePerNight"] ?? 0).toDouble();
    return (price * nights) + serviceFee;
  }

  //Trip Modal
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

  //Payment upload function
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
      // base64 makes data bigger (~33%), so keep it modest
      if (base64Str.length > 800000) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Image too large. Please choose a smaller screenshot.")),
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Light grey background for contrast
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          "Request booking",
          style: TextStyle(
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
                    title: "Your Booking",
                    child: Column(
                      children: [
                        _buildBookingRow(
                          "Check-in",
                          checkIn == null
                              ? "Select date"
                              : "${checkIn!.day}/${checkIn!.month}/${checkIn!.year}",
                          showChange: true,
                          onTap: _openTripModal,
                        ),

                        const SizedBox(height: 16),

                        _buildBookingRow(
                          "Checkout",
                          checkOut == null
                              ? "Select date"
                              : "${checkOut!.day}/${checkOut!.month}/${checkOut!.year}",
                          showChange: true,
                          onTap: _openTripModal,
                        ),

                        const SizedBox(height: 16),

                        _buildBookingRow(
                          "Guests",
                          "$guests guest${guests > 1 ? "s" : ""}",
                          showChange: true,
                          onTap: _openTripModal,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 3. Price Details Section
                  _buildSectionContainer(
                    title: "Price details",
                    child: Column(
                      children: [
                        _buildPriceRow(
                          "Price",
                          "RM${widget.room["pricePerNight"]} x $nights night",
                        ),

                        _buildPriceRow("Service fee", "RM$serviceFee"),

                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.0),
                          child: Divider(),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Total Price", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text("RM${totalPrice.toStringAsFixed(0)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 4. Payment / Upload Section
                  _buildSectionContainer(
                    title: "Payment",
                    trailing: const Text(
                      "Show QR/Bank Details",
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        const Text(
                          "Upload your proof of payment",
                          style: TextStyle(color: Colors.grey, fontSize: 13),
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
                                  "Select file",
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
                  const SizedBox(height: 20), // Extra space at bottom of scroll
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
                      Text("Total amount", style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text("RM${totalPrice.toStringAsFixed(0)}", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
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
                    child: const Text(
                      "Submit Booking",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Functions ---
  Future<void> _submitBooking() async {
    final BookingService _bookingService = BookingService();

      if (checkIn == null || checkOut == null || nights == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select valid dates")),
        );
        return;
      }

      if (paymentProofBase64 == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please upload payment proof")),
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

        if (!mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BookingSubmittedScreen(bookingData: {
            'unitTitle': widget.room['title'],
            'unitFloor': widget.room['floor'],
            'unitBedroom': widget.room['bedroom'],
            'checkIn': checkIn,
            'checkOut': checkOut,
            'guests': guests,
          },)),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Booking request submitted")),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to submit booking: $e")),
        );
      }
    }

    // --- Widgets ---
  Widget _buildPropertyCard() {
    final title = widget.room["title"] ?? "Untitled Unit";
    final location = widget.room["floor"] ?? "No location";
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
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(location, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildIconText(Icons.bed, "$bedrooms room"),
                    const SizedBox(width: 10),
                    _buildIconText(Icons.bathtub_outlined, "$bath bath"),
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
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
                      ),
                      TextSpan(
                        text: "/night",
                        style: TextStyle(color: Colors.grey, fontSize: 11),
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
          const SizedBox(height: 16), // Divider line in screenshot looks like space + divider or just space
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
                Text(label,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(value,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
              ],
            ),
            if (showChange)
              GestureDetector(
                onTap: onTap,
                child: const Text(
                  "Change",
                  style: TextStyle(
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