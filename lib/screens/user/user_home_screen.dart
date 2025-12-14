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


class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({Key? key}) : super(key: key);

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final HomestayService _homestayService = HomestayService();
  String firstName = "";
  bool isLoadingUser = true;
  DateTime? checkInDate;
  DateTime? checkOutDate;
  double guests = 1;


  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // 🔄 Always reload auth user
      await user.reload();
      final refreshedUser = FirebaseAuth.instance.currentUser!;
      final authEmail = refreshedUser.email;

      final userRef =
      FirebaseFirestore.instance.collection('users').doc(refreshedUser.uid);

      final snapshot = await userRef.get();

      if (!snapshot.exists) return;

      final data = snapshot.data() as Map<String, dynamic>;
      final firestoreEmail = data['email'];

      // ✅ Sync Firestore email ONLY if Auth email changed
      if (authEmail != null && authEmail != firestoreEmail) {
        await userRef.update({"email": authEmail});
      }

      if (!mounted) return;

      setState(() {
        firstName = data['firstName'] ?? "";
        isLoadingUser = false;
      });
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
          initialAdults: 1,
          initialChildren: 0,
          initialInfants: 0,
          onApply: (newCheckIn, newCheckOut, totalGuests) {
            setState(() {
              checkInDate = newCheckIn;
              checkOutDate = newCheckOut;
              guests = totalGuests.toDouble();
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Color(0xFF006D77),   // MAKE STATUS BAR TEAL
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
            Stack(
            clipBehavior: Clip.none,
            children: [

              // --------------------------------------------------
              // 1. HEADER
              // --------------------------------------------------
              Container(
                height: 300 + MediaQuery.of(context).padding.top,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF007E8F),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 20,
                  left: 20,
                  right: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting
                    Text(
                      isLoadingUser ? "Hey 👋" : "Hey $firstName 👋",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      "Let’s start your journey!",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // --------------------------------------------------
              // 2. NOTIFICATION ICON (FLOATING)
              // --------------------------------------------------
              Positioned(
                top: MediaQuery.of(context).padding.top + 20,
                right: 25,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const UserNotificationScreen()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Color(0xFF007E8F),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                    child: const Icon(
                      Icons.notifications_none,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),


              // --------------------------------------------------
              // 3. SEARCH CARD (NOW CORRECTLY POSITIONED)
              // --------------------------------------------------
              Positioned(
                left: 20,
                right: 20,
                top: 130 + MediaQuery.of(context).padding.top,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [

                      // ================== DATE FIELD ==================
                      TextField(
                        readOnly: true,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.calendar_today),
                          hintText: checkInDate == null && checkOutDate == null
                              ? "Select Date"
                              : "${DateFormat('dd MMM yyyy').format(checkInDate!)}  -  ${checkOutDate == null ? '...' : DateFormat('dd MMM yyyy').format(checkOutDate!)}",
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onTap: _openTripModal,   // <--- open the modal
                      ),

                      const SizedBox(height: 15),

                      // ================== GUEST FIELD ==================
                      TextField(
                        readOnly: true,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.group_outlined),
                          hintText: guests == 1
                              ? "1 guest"
                              : "${guests.toInt()} guests",
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onTap: _openTripModal,   // <--- same modal
                      ),


                      const SizedBox(height: 20),

                      // SEARCH button
                      Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFF007E8F),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Center(
                          child: Text(
                            "Search",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

            const SizedBox(height: 130),

              // BROWSE OUR UNIT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Browse our unit",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const UserViewAllScreen()),
                        );
                      },
                      child: const Text(
                        "View all",
                        style: TextStyle(
                          color: Colors.teal,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                  ],
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                height: 260,
                child: StreamBuilder<QuerySnapshot>(
                  stream: _homestayService.streamUnits(limit: 3),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text("No rooms available yet"));
                    }

                    final docs = snapshot.data!.docs;

                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final doc = docs[index];

                        // ALWAYS build room this way
                        final room = roomFromUnitDoc(doc);

                        final imageUrl = room['imageUrl'] ??
                            'https://via.placeholder.com/400x300?text=Room';
                        final title = room['title'] ?? 'Unit';
                        final floor = room['floor'] ?? '';
                        final priceNumber = room['pricePerNight'] ?? 0;
                        final priceText = "RM$priceNumber/night";
                        final ratingText = (room['rating'] ?? 0).toString();

                        return Padding(
                          padding: EdgeInsets.only(
                            right: index == docs.length - 1 ? 0 : 15,
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => UserUnitDetailScreen(room: room),
                                ),
                              );
                            },
                            child: _roomItem(
                              imageUrl,
                              title,
                              floor,
                              priceText,
                              ratingText,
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
        ),
      ),
    );
  }

  // Room Card
  Widget _roomItem(String img, String name, String floor, String price, String rating) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20), topRight: Radius.circular(20)),
            child: Image.network(img, height: 130, width: double.infinity, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Row(children: [
                  const Icon(Icons.place, size: 16, color: Colors.grey),
                  const SizedBox(width: 5),
                  Text(floor, style: const TextStyle(color: Colors.grey))
                ]),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(price,
                        style: const TextStyle(
                            fontSize: 16, color: Colors.teal, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    const Icon(Icons.star, color: Colors.amber, size: 18),
                    Text(rating),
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







