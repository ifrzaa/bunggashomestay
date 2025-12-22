import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// Utils import
import '/utils/unit_mapper.dart';
// Widget import
import '/widgets/trip_filter_bottom_sheet.dart';
// Service import
import '/services/homestay_service.dart';

// Import screen
import 'user_notification_screen.dart';
import 'user_view_all_screen.dart';
import 'user_unit_details.dart';
import 'searchresults_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({Key? key}) : super(key: key);

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final HomestayService _homestayService = HomestayService();
  String firstName = "";
  bool isLoadingUser = true;

  // Search State
  DateTime? checkInDate;
  DateTime? checkOutDate;
  int guests = 1;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      await user.reload();
      final refreshedUser = FirebaseAuth.instance.currentUser!;

      final userRef =
      FirebaseFirestore.instance.collection('users').doc(refreshedUser.uid);
      final snapshot = await userRef.get();

      if (snapshot.exists) {
        final data = snapshot.data() as Map<String, dynamic>;
        if (mounted) {
          setState(() {
            firstName = data['firstName'] ?? "";
            isLoadingUser = false;
          });
        }
      }
    } catch (e) {
      debugPrint("ERROR loading user: $e");
    }
  }

  void _openTripModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return TripFilterBottomSheet(
          initialCheckIn: checkInDate,
          initialCheckOut: checkOutDate,
          initialAdults: guests,
          initialChildren: 0,
          initialInfants: 0,
          onApply: (newCheckIn, newCheckOut, totalGuests) {
            setState(() {
              checkInDate = newCheckIn;
              checkOutDate = newCheckOut;
              guests = totalGuests;
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Header is ~320px. Search card starts at 150px and is ~280px tall.
    final double stackHeight = 460 + MediaQuery.of(context).padding.top;

    // Theme Colors
    const Color primaryDark = Color(0xFF006D77);
    const Color primaryLight = Color(0xFF007E8F);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA), // Slightly off-white for modern feel
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent, // Transparent for gradient
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: stackHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // --- HEADER ---
                    Container(
                      height: 300 + MediaQuery.of(context).padding.top,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [primaryDark, primaryLight],
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(40),
                          bottomRight: Radius.circular(40),
                        ),
                      ),
                      padding: EdgeInsets.only(
                        top: MediaQuery.of(context).padding.top + 20,
                        left: 24,
                        right: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isLoadingUser
                                        ? "Hello 👋"
                                        : "Hello, $firstName 👋",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    "Find your\nperfect stay",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 32,
                                      height: 1.1,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              // --- NOTIFICATION ICON ---
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                          const UserNotificationScreen()));
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white.withOpacity(0.2),
                                        width: 1),
                                  ),
                                  child: const Icon(Icons.notifications_outlined,
                                      color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // --- SEARCH CARD ---
                    Positioned(
                      left: 24,
                      right: 24,
                      top: 160 + MediaQuery.of(context).padding.top,
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(32),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF007E8F).withOpacity(0.08),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Date Field
                            _buildModernInput(
                              icon: Icons.calendar_today_rounded,
                              text: checkInDate == null
                                  ? "Select Dates"
                                  : "${DateFormat('dd MMM').format(checkInDate!)} - ${DateFormat('dd MMM').format(checkOutDate!)}",
                              isPlaceholder: checkInDate == null,
                              onTap: _openTripModal,
                            ),
                            const SizedBox(height: 16),

                            // Guest Field
                            _buildModernInput(
                              icon: Icons.person_outline_rounded,
                              text: "$guests guests",
                              isPlaceholder: false,
                              onTap: _openTripModal,
                            ),
                            const SizedBox(height: 24),

                            // --- SEARCH BUTTON ---
                            SizedBox(
                              height: 56,
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryLight,
                                  shadowColor: primaryLight.withOpacity(0.4),
                                  elevation: 8,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                onPressed: () {
                                  // Validation
                                  if (checkInDate == null ||
                                      checkOutDate == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            "Please select check-in and check-out dates"),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                    return;
                                  }

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => SearchResultsScreen(
                                        checkIn: checkInDate!,
                                        checkOut: checkOutDate!,
                                        guests: guests,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text(
                                  "Search Now",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // --- BROWSE OUR UNIT ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Explore Units",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const UserViewAllScreen()));
                      },
                      child: Row(
                        children: const [
                          Text("View all",
                              style: TextStyle(
                                  color: primaryLight,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600)),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_ios_rounded,
                              size: 14, color: primaryLight),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // --- HORIZONTAL LIST ---
              SizedBox(
                height: 280, // Increased height slightly for better spacing
                child: StreamBuilder<QuerySnapshot>(
                  stream: _homestayService.streamUnits(limit: 3),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                          child: Text("No rooms available yet"));
                    }

                    final docs = snapshot.data!.docs;

                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final room = roomFromUnitDoc(docs[index]);

                        return Padding(
                          padding: EdgeInsets.only(
                              right: index == docs.length - 1 ? 0 : 20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      UserUnitDetailScreen(room: room),
                                ),
                              );
                            },
                            child: _roomItem(
                              room['imageUrl'],
                              room['title'],
                              room['floor'],
                              "RM${room['pricePerNight']}",
                              (room['rating'] ?? 0).toString(),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---

  // Sleek Input Field
  Widget _buildModernInput({
    required IconData icon,
    required String text,
    required bool isPlaceholder,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F8FA), // Cool grey background
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF007E8F), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: isPlaceholder ? Colors.grey[500] : Colors.black87,
                  fontSize: 16,
                  fontWeight: isPlaceholder ? FontWeight.normal : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Modern Room Card Widget
  Widget _roomItem(
      String img, String name, String floor, String price, String rating) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Section
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                child: Image.network(
                  img,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              // Rating Badge Overlay
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        rating,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Content Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      floor,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      price,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Color(0xFF007E8F),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      "/night",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}