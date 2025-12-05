import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';


// Import screen
import 'user_notification_screen.dart';
import 'user_view_all_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({Key? key}) : super(key: key);

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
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
      if (user != null) {
        // Fetch Firestore data
        DocumentSnapshot snapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (snapshot.exists) {
          setState(() {
            firstName = snapshot['firstName']; // field from Firestore
            isLoadingUser = false;
          });
        }
      }
    } catch (e) {
      print("ERROR loading user: $e");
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

              // BROWSE OUR ROOM
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Browse our room",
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
                  stream: FirebaseFirestore.instance
                      .collection('units')
                      .snapshots(),
                  builder: (context, snapshot) {
                    // Loading state
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // No data / empty collection
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text("No rooms available yet"));
                    }

                    final docs = snapshot.data!.docs;

                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index].data() as Map<String, dynamic>;

                        final imageUrl = data['imageUrl'] as String? ??
                            'https://via.placeholder.com/400x300?text=Room';
                        final title = data['title'] as String? ?? 'Unit';
                        final floor = data['floor'] as String? ?? '';
                        final priceNumber = data['pricePerNight'] ?? 0;
                        final priceText = "RM$priceNumber/night";
                        final ratingText = (data['rating'] ?? 0).toString();

                        return Padding(
                          padding: EdgeInsets.only(right: index == docs.length - 1 ? 0 : 15),
                          child: _roomItem(
                            imageUrl,
                            title,
                            floor,
                            priceText,
                            ratingText,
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

// ======================================================================
//   TRIP FILTER BOTTOM SHEET (DATE RANGE + GUESTS)
// ======================================================================
class TripFilterBottomSheet extends StatefulWidget {
  final DateTime? initialCheckIn;
  final DateTime? initialCheckOut;
  final int initialAdults;
  final int initialChildren;
  final int initialInfants;
  final void Function(DateTime?, DateTime?, int) onApply;

  const TripFilterBottomSheet({
    Key? key,
    required this.initialCheckIn,
    required this.initialCheckOut,
    required this.initialAdults,
    required this.initialChildren,
    required this.initialInfants,
    required this.onApply,
  }) : super(key: key);

  @override
  State<TripFilterBottomSheet> createState() => _TripFilterBottomSheetState();
}

class _TripFilterBottomSheetState extends State<TripFilterBottomSheet> {
  int currentTab = 0; // 0 = check-in, 1 = checkout, 2 = guest

  late DateTime visibleMonth;
  DateTime? checkIn;
  DateTime? checkOut;

  int adults = 1;
  int children = 0;
  int infants = 0;

  @override
  void initState() {
    super.initState();
    checkIn = widget.initialCheckIn;
    checkOut = widget.initialCheckOut;

    visibleMonth = (checkIn ?? DateTime.now());
    visibleMonth = DateTime(visibleMonth.year, visibleMonth.month, 1);

    adults = widget.initialAdults;
    children = widget.initialChildren;
    infants = widget.initialInfants;
  }

  int get totalGuests => adults + children + infants;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Handle
          const Padding(
            padding: EdgeInsets.only(top: 12, bottom: 10),
            child: SizedBox(
              width: 42,
              height: 5,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.all(Radius.circular(100)),
                ),
              ),
            ),
          ),

          // Title + Close
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "When’s your trip?",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, size: 26),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // Segmented control
          _buildSegmentedControl(),

          const SizedBox(height: 15),

          // Content
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: currentTab == 2
                  ? _buildGuestSelector()
                  : _buildCalendar(),
            ),
          ),

          // Footer buttons
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        checkIn = null;
                        checkOut = null;
                        adults = 1;
                        children = 0;
                        infants = 0;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Clear",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onApply(checkIn, checkOut, totalGuests);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF007E8F),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ----------------- Segmented control -----------------
  Widget _buildSegmentedControl() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          _segmentItem("Check-in", 0),
          _segmentItem("Checkout", 1),
          _segmentItem("Guest", 2),
        ],
      ),
    );
  }

  Widget _segmentItem(String label, int index) {
    final bool active = (currentTab == index);
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => currentTab = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF007E8F) : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ----------------- Calendar -----------------
  Widget _buildCalendar() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final firstDayOfMonth =
    DateTime(visibleMonth.year, visibleMonth.month, 1);
    final daysInMonth =
        DateTime(visibleMonth.year, visibleMonth.month + 1, 0).day;

    // weekday: Mon = 1, ..., Sun = 7. We want Sun=0
    final int startWeekdayIndex = (firstDayOfMonth.weekday % 7); // 0..6
    final int totalCells = startWeekdayIndex + daysInMonth;
    final int gridCount = (totalCells <= 35) ? 35 : 42;

    return Column(
      children: [
        // Month navigation
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    visibleMonth = DateTime(
                      visibleMonth.year,
                      visibleMonth.month - 1,
                      1,
                    );
                  });
                },
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                DateFormat('MMMM yyyy').format(visibleMonth),
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    visibleMonth = DateTime(
                      visibleMonth.year,
                      visibleMonth.month + 1,
                      1,
                    );
                  });
                },
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Weekday row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _WeekdayLabel("Sun"),
              _WeekdayLabel("Mon"),
              _WeekdayLabel("Tue"),
              _WeekdayLabel("Wed"),
              _WeekdayLabel("Thu"),
              _WeekdayLabel("Fri"),
              _WeekdayLabel("Sat"),
            ],
          ),
        ),

        const SizedBox(height: 8),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: gridCount,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemBuilder: (_, index) {
                final dayNumber = index - startWeekdayIndex + 1;

                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return const SizedBox.shrink();
                }

                final date = DateTime(
                    visibleMonth.year, visibleMonth.month, dayNumber);

                final bool disabled = date.isBefore(today);

                final bool isCheckIn =
                (checkIn != null && _isSameDay(date, checkIn!));
                final bool isCheckOut =
                (checkOut != null && _isSameDay(date, checkOut!));
                final bool inRange = checkIn != null &&
                    checkOut != null &&
                    date.isAfter(checkIn!) &&
                    date.isBefore(checkOut!);

                Color bg = Colors.transparent;
                Color textColor = disabled ? Colors.grey.shade400 : Colors.black;

                if (inRange) {
                  bg = const Color(0xFFE0F3F4); // light teal
                }
                if (isCheckIn || isCheckOut) {
                  bg = const Color(0xFF007E8F);
                  textColor = Colors.white;
                }

                return GestureDetector(
                  onTap: disabled ? null : () => _onDateSelected(date),
                  child: Container(
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      dayNumber.toString(),
                      style: TextStyle(
                        color: textColor,
                        fontWeight:
                        (isCheckIn || isCheckOut || inRange)
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      if (currentTab == 0) {
        // Select check-in
        checkIn = date;
        if (checkOut != null && checkOut!.isBefore(checkIn!)) {
          checkOut = null;
        }
      } else {
        // Select checkout
        if (checkIn == null || date.isBefore(checkIn!)) {
          checkIn = date;
          checkOut = null;
        } else {
          checkOut = date;
        }
      }
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // ----------------- Guest selector -----------------
  Widget _buildGuestSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GuestRow(
            label: "Adults",
            subtitle: "Ages 13 or above",
            initialCount: adults,
            onChanged: (value) {
              setState(() => adults = value);
            },
          ),
          const SizedBox(height: 15),
          _GuestRow(
            label: "Children",
            subtitle: "Ages 2-12",
            initialCount: children,
            onChanged: (value) {
              setState(() => children = value);
            },
          ),
          const SizedBox(height: 15),
          _GuestRow(
            label: "Infants",
            subtitle: "Under 2",
            initialCount: infants,
            onChanged: (value) {
              setState(() => infants = value);
            },
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// Small weekday label
class _WeekdayLabel extends StatelessWidget {
  final String text;
  const _WeekdayLabel(this.text, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        color: Colors.grey,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// Guest row (Adults / Children / Infants)
class _GuestRow extends StatefulWidget {
  final String label;
  final String subtitle;
  final int initialCount;
  final ValueChanged<int> onChanged;

  const _GuestRow({
    Key? key,
    required this.label,
    required this.subtitle,
    required this.initialCount,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<_GuestRow> createState() => _GuestRowState();
}

class _GuestRowState extends State<_GuestRow> {
  late int count;

  @override
  void initState() {
    super.initState();
    count = widget.initialCount;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.label, style: const TextStyle(fontSize: 16)),
              Text(
                widget.subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        _circleBtn(Icons.remove, () {
          if (count > 0) {
            setState(() => count--);
            widget.onChanged(count);
          }
        }),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            count.toString(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        _circleBtn(Icons.add, () {
          setState(() => count++);
          widget.onChanged(count);
        }),
      ],
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32,
        width: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Icon(icon, size: 18, color: Colors.black87),
      ),
    );
  }
}





