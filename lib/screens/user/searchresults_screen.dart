import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// Utils import
import '/utils/unit_mapper.dart';
import '/utils/language_helper.dart'; // SIMULATED CR-03
// Widgets import
import '/widgets/trip_filter_bottom_sheet.dart';
import '/widgets/unit_widgets.dart';
// Screen import
import 'user_unit_details.dart';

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
      // Get ALL Units
      final unitsSnapshot = await FirebaseFirestore.instance.collection('units').get();
      final allUnits = unitsSnapshot.docs.map((doc) => roomFromUnitDoc(doc)).toList();

      // Get Bookings that conflict with our dates
      final bookingsSnapshot = await FirebaseFirestore.instance
          .collection('bookings')
          .where('status', whereIn: ['Pending', 'Confirmed', 'Approved'])
          .get();

      final Set<String> bookedUnitIds = {};

      for (var doc in bookingsSnapshot.docs) {
        final data = doc.data();
        final DateTime bookStart = (data['checkIn'] as Timestamp).toDate();
        final DateTime bookEnd = (data['checkOut'] as Timestamp).toDate();

        // Use LOCAL state (_checkIn/_checkOut) for filtering
        if (bookStart.isBefore(_checkOut) && bookEnd.isAfter(_checkIn)) {
          bookedUnitIds.add(data['unitId']);
        }
      }

      // Filter Units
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
    // Calculate nights using local state
    final int nights = _checkOut.difference(_checkIn).inDays;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(languageLogic.translate('available_room'), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Make Summary Bar Clickable
          InkWell(
            onTap: _openTripModal, // Click to change dates
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSummaryItem(languageLogic.translate('check_in'), DateFormat('dd MMM').format(_checkIn), isBlue: true),
                  _buildSummaryItem("Duration", "$nights Nights", isBoxed: true),
                  _buildSummaryItem(languageLogic.translate('check_out'), DateFormat('dd MMM').format(_checkOut), isBlue: true),
                  _buildSummaryItem(languageLogic.translate('guest'), "$_guests ${languageLogic.translate('guests_label')}", isBlue: true),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // RESULTS LIST
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _availableUnits.isEmpty
                ? Center(child: Text(languageLogic.translate('no_rooms_for_dates')))
                : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _availableUnits.length,
              itemBuilder: (context, index) {
                final unit = _availableUnits[index];

                // Use the shared UnitCard widget
                return UnitCard(
                  room: unit,
                  // Override the tap to pass the dates (_checkIn/_checkOut)
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UserUnitDetailScreen(
                          room: unit,
                          checkIn: _checkIn,   // Passing the specific search dates
                          checkOut: _checkOut,
                          guests: _guests,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ================ //
  // --- WIDGETS --- //
  // =============== //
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
}