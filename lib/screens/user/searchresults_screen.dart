import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// Import your Unit Details screen
import 'user_unit_details.dart';
// Import your Utils
import '/utils/unit_mapper.dart';
// Import the Filter Bottom Sheet
import '/widgets/trip_filter_bottom_sheet.dart';

class SearchResultsScreen extends StatefulWidget {
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;

  const SearchResultsScreen({
    super.key,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _availableUnits = [];

  // 1. Local State variables to allow updates [cite: 258]
  late DateTime _checkIn;
  late DateTime _checkOut;
  late int _guests;

  @override
  void initState() {
    super.initState();
    // Initialize with data passed from Home Screen [cite: 216]
    _checkIn = widget.checkIn;
    _checkOut = widget.checkOut;
    _guests = widget.guests;

    _fetchAvailableUnits();
  }

  // 2. Open Filter Modal to Change Dates (Logic from UserHomeScreen) [cite: 265, 266]
  void _openTripModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return TripFilterBottomSheet(
          initialCheckIn: _checkIn,
          initialCheckOut: _checkOut,
          initialAdults: _guests,
          initialChildren: 0,
          initialInfants: 0,
          onApply: (newCheckIn, newCheckOut, totalGuests) {
            setState(() {
              // Use '?? _checkIn' to fallback if user cancels date selection but returns guests
              _checkIn = newCheckIn ?? _checkIn;
              _checkOut = newCheckOut ?? _checkOut;
              _guests = totalGuests;
              _isLoading = true; // Show loading while refetching
            });
            // Refetch data with new dates
            _fetchAvailableUnits();
          },
        );
      },
    );
  }

  Future<void> _fetchAvailableUnits() async {
    try {
      // 1. Get ALL Units [cite: 219]
      final unitsSnapshot = await FirebaseFirestore.instance.collection('units').get();
      final allUnits = unitsSnapshot.docs.map((doc) => roomFromUnitDoc(doc)).toList();

      // 2. Get Bookings that conflict with our dates [cite: 220]
      final bookingsSnapshot = await FirebaseFirestore.instance
          .collection('bookings')
          .where('status', whereIn: ['Pending', 'Confirmed', 'Approved'])
          .get();

      final Set<String> bookedUnitIds = {};

      for (var doc in bookingsSnapshot.docs) {
        final data = doc.data();
        final DateTime bookStart = (data['checkIn'] as Timestamp).toDate();
        final DateTime bookEnd = (data['checkOut'] as Timestamp).toDate();

        // 3. Use LOCAL state (_checkIn/_checkOut) for filtering [cite: 223]
        if (bookStart.isBefore(_checkOut) && bookEnd.isAfter(_checkIn)) {
          bookedUnitIds.add(data['unitId']);
        }
      }

      // 3. Filter Units [cite: 224]
      final available = allUnits.where((unit) {
        final String id = unit['docId'];
        // Optional: Add logic here to filter by max guests if your unit data supports it
        // if ((unit['maxGuests'] ?? 10) < _guests) return false;
        return !bookedUnitIds.contains(id);
      }).toList();

      setState(() {
        _availableUnits = available;
        _isLoading = false;
      });

    } catch (e) {
      debugPrint("Error searching units: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Calculate nights using local state [cite: 228]
    final int nights = _checkOut.difference(_checkIn).inDays;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Available Room", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.black),
            onPressed: () {},
          )
        ],
      ),
      body: Column(
        children: [
          // 4. Make Summary Bar Clickable [cite: 231]
          InkWell(
            onTap: _openTripModal, // Click to change dates
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSummaryItem("Check-in", DateFormat('dd MMM').format(_checkIn), isBlue: true),
                  _buildSummaryItem("Duration", "$nights Nights", isBoxed: true),
                  _buildSummaryItem("Check-out", DateFormat('dd MMM').format(_checkOut), isBlue: true),
                  _buildSummaryItem("Guest", "$_guests guest", isBlue: true),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // RESULTS LIST [cite: 233]
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _availableUnits.isEmpty
                ? const Center(child: Text("No rooms available for these dates."))
                : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _availableUnits.length,
              itemBuilder: (context, index) {
                final unit = _availableUnits[index];
                return _buildUnitCard(context, unit);
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGETS ---

  Widget _buildSummaryItem(String label, String value, {bool isBlue = false, bool isBoxed = false}) {
    if (isBoxed) {
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(value.replaceAll(' Nights', 'N'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isBlue ? const Color(0xFF2C6BED) : Colors.black)),
      ],
    );
  }

  Widget _buildUnitCard(BuildContext context, Map<String, dynamic> unit) {
    final imageUrl = unit['imageUrl'] ?? 'https://via.placeholder.com/400';
    final title = unit['title'] ?? 'Unit';
    final floor = unit['floor'] ?? 'Ground Floor';
    final price = unit['pricePerNight'] ?? 0;
    final rating = unit['rating'] ?? 0.0;

    return GestureDetector(
      onTap: () {
        // 5. Pass the Updated Dates to Details Screen
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => UserUnitDetailScreen(
                room: unit,
                // Pass these so the user doesn't have to select them again
                // Note: Ensure UserUnitDetailScreen accepts these parameters!
                checkIn: _checkIn,
                checkOut: _checkOut,
                guests: _guests,
              )
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Image.network(imageUrl, height: 180, width: double.infinity, fit: BoxFit.cover),
                ),
                Positioned(
                  bottom: 10, left: 15,
                  child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20, shadows: [Shadow(color: Colors.black54, blurRadius: 4)])),
                ),
                Positioned(
                  bottom: 10, right: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Text(rating.toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        const Icon(Icons.star, color: Colors.white, size: 12),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(floor, style: TextStyle(color: Colors.grey[500], fontSize: 14)),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Standard double room\nNo prepayment", style: TextStyle(color: Colors.black87, fontSize: 14)),
                      Text("RM$price", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black87)),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}