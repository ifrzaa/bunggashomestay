import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// Utils import
import '/utils/unit_mapper.dart';
import '/utils/constants.dart';
import '/utils/language_helper.dart'; // Import Language Helper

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

              // FIX: Prevent null checkout if check-in is selected
              // If user picks Check-In but no Check-Out, default to next day
              if (newCheckIn != null && newCheckOut == null) {
                checkOutDate = newCheckIn.add(const Duration(days: 1));
              } else {
                checkOutDate = newCheckOut;
              }

              guests = totalGuests;
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Header is ~320px.
    // Search card starts at 150px and is ~280px tall.
    final double stackHeight = 460 + MediaQuery.of(context).padding.top;

    // 1. Wrap everything in ListenableBuilder to update on language change
    return ListenableBuilder(
      listenable: languageLogic,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: AppColors.homeBackground,
          body: AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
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
                              colors: [
                                AppColors.primaryDark,
                                AppColors.primaryLight
                              ],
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
                                        // 2. Localized Greeting
                                        isLoadingUser
                                            ? "${languageLogic.translate('hello')} 👋"
                                            : "${languageLogic.translate('hello')}, $firstName 👋",
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.9),
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        // 3. Localized Title "Find your perfect place"
                                        languageLogic.translate('find_place'),
                                        style: AppTextStyles.homeHeroTitle,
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
                                    child: StreamBuilder<QuerySnapshot>(
                                      // Listen for unread notifications for the current user
                                      stream: FirebaseAuth.instance.currentUser != null
                                          ? FirebaseFirestore.instance
                                          .collection('users')
                                          .doc(FirebaseAuth.instance.currentUser!.uid)
                                          .collection('notifications')
                                          .where('read', isEqualTo: false) // Only count unread
                                          .snapshots()
                                          : const Stream.empty(),
                                      builder: (context, snapshot) {
                                        // Check if we have unread items
                                        bool hasUnread = snapshot.hasData && snapshot.data!.docs.isNotEmpty;

                                        return Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            // The Icon Container
                                            Container(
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

                                            // The Red Dot Badge
                                            if (hasUnread)
                                              Positioned(
                                                top: 0,
                                                right: 0,
                                                child: Container(
                                                  width: 12,
                                                  height: 12,
                                                  decoration: BoxDecoration(
                                                    color: Colors.red,
                                                    shape: BoxShape.circle,
                                                    border: Border.all(color: AppColors.primaryDark, width: 2), // Adds a border to make it pop
                                                  ),
                                                ),
                                              ),
                                          ],
                                        );
                                      },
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
                                  color: AppColors.primaryLight.withOpacity(0.08),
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
                                      ? languageLogic.translate('select_dates') // Localized
                                      : "${DateFormat('dd MMM').format(checkInDate!)} - ${DateFormat('dd MMM').format(checkOutDate!)}",
                                  isPlaceholder: checkInDate == null,
                                  onTap: _openTripModal,
                                ),
                                const SizedBox(height: 16),

                                // Guest Field
                                _buildModernInput(
                                  icon: Icons.person_outline_rounded,
                                  text: "$guests ${languageLogic.translate('guests_label')}", // Localized "guests"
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
                                      backgroundColor: AppColors.primaryLight,
                                      shadowColor:
                                      AppColors.primaryLight.withOpacity(0.4),
                                      elevation: 8,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    onPressed: () {
                                      // Validation
                                      if (checkInDate == null ||
                                          checkOutDate == null) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              languageLogic.translate('select_dates'),
                                            ),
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
                                    child: Text(
                                      languageLogic.translate('search_btn'), // Localized
                                      style: AppTextStyles.buttonText,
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
                        Text(
                          languageLogic.translate('explore_units'), // Localized
                          style: AppTextStyles.sectionTitle,
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const UserViewAllScreen()));
                          },
                          child: Row(
                            children: [
                              Text(languageLogic.translate('view_all'), // Localized
                                  style: const TextStyle(
                                      color: AppColors.primaryLight,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(width: 4),
                              const Icon(Icons.arrow_forward_ios_rounded,
                                  size: 14, color: AppColors.primaryLight),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // --- HORIZONTAL LIST ---
                  SizedBox(
                    height: 280,
                    child: StreamBuilder<QuerySnapshot>(
                      stream: _homestayService.streamUnits(limit: 3),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Center(
                              child: Text(languageLogic.translate('no_rooms'))); // Localized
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
                                  "${AppStrings.currencySymbol}${(room['pricePerNight'] as num).toStringAsFixed(0)}",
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
      },
    );
  }

  // --- HELPER WIDGETS ---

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
          color: AppColors.inputBackground,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryLight, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: isPlaceholder ? Colors.grey[500] : Colors.black87,
                  fontSize: 16,
                  fontWeight:
                  isPlaceholder ? FontWeight.normal : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
                          color: AppColors.ratingStar, size: 16),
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
                      style: AppTextStyles.priceText,
                    ),
                    Text(
                      languageLogic.translate('per_night'), // Localized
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