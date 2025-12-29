import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '/utils/language_helper.dart'; // Import Language Helper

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
    // 1. Wrap with ListenableBuilder to listen for language changes
    return ListenableBuilder(
      listenable: languageLogic,
      builder: (context, child) {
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
                    Text(
                      languageLogic.translate('trip_title'), // Localized
                      style: const TextStyle(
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
                        child: Text(
                          languageLogic.translate('clear'), // Localized
                          style: const TextStyle(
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
                        child: Text(
                          languageLogic.translate('done'), // Localized
                          style: const TextStyle(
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
      },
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
          _segmentItem(languageLogic.translate('check_in'), 0), // Localized
          _segmentItem(languageLogic.translate('check_out'), 1), // Localized
          _segmentItem(languageLogic.translate('guest'), 2), // Localized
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
              // Use current Locale for correct month name
              Text(
                DateFormat('MMMM yyyy', languageLogic.currentLocale.languageCode).format(visibleMonth),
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

        // Weekday row (Localized)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              WeekdayLabel(languageLogic.translate('sun')),
              WeekdayLabel(languageLogic.translate('mon')),
              WeekdayLabel(languageLogic.translate('tue')),
              WeekdayLabel(languageLogic.translate('wed')),
              WeekdayLabel(languageLogic.translate('thu')),
              WeekdayLabel(languageLogic.translate('fri')),
              WeekdayLabel(languageLogic.translate('sat')),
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
          GuestRow(
            label: languageLogic.translate('adults'), // Localized
            subtitle: languageLogic.translate('adults_desc'), // Localized
            initialCount: adults,
            onChanged: (value) {
              setState(() => adults = value);
            },
          ),
          const SizedBox(height: 15),
          GuestRow(
            label: languageLogic.translate('children'), // Localized
            subtitle: languageLogic.translate('children_desc'), // Localized
            initialCount: children,
            onChanged: (value) {
              setState(() => children = value);
            },
          ),
          const SizedBox(height: 15),
          GuestRow(
            label: languageLogic.translate('infants'), // Localized
            subtitle: languageLogic.translate('infants_desc'), // Localized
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
class WeekdayLabel extends StatelessWidget {
  final String text;
  const WeekdayLabel(this.text, {Key? key}) : super(key: key);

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
class GuestRow extends StatefulWidget {
  final String label;
  final String subtitle;
  final int initialCount;
  final ValueChanged<int> onChanged;

  const GuestRow({
    Key? key,
    required this.label,
    required this.subtitle,
    required this.initialCount,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<GuestRow> createState() => GuestRowState();
}

class GuestRowState extends State<GuestRow> {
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