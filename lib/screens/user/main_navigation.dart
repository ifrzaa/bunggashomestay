import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

// Import screens
import 'user_home_screen.dart';
import '../ai_chatbot_screen.dart';
import 'user_booking_screen.dart';
import 'user_profile_screen.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;

  const MainNavigation({Key? key, this.initialIndex = 0}) : super(key: key);

  @override
  _MainNavigationState createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int _page;

  @override
  void initState() {
    super.initState();
    _page = widget.initialIndex;
  }

  final List<Widget> pages = [
    const UserHomeScreen(),
    AiChatbotScreen(),
    UserBookingScreen(),
    UserProfileScreen(),
  ];

  final GlobalKey<CurvedNavigationBarState> _navKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[_page],

      bottomNavigationBar: CurvedNavigationBar(
        key: _navKey,
        index: _page,
        height: 60,
        backgroundColor: Colors.transparent,
        color: const Color(0xFF007E8F),
        buttonBackgroundColor: const Color(0xFF007E8F),
        animationDuration: const Duration(milliseconds: 300),

        items: <Widget>[
          _navIcon(Icons.home, 0),
          _navIcon(Icons.chat_bubble_outline, 1),
          _navIcon(Icons.calendar_month, 2),
          _navIcon(Icons.person_outline, 3),
        ],

        onTap: (index) {
          setState(() => _page = index);
        },
      ),
    );
  }

  Widget _navIcon(IconData icon, int index) {
    bool isSelected = _page == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 230),
      width: isSelected ? 60 : 45,
      height: isSelected ? 60 : 45,
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: isSelected ? 36 : 28,
        color: Colors.white,
      ),
    );
  }
}

