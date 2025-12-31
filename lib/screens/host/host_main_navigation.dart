import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'host_homepage_screen.dart';
import 'host_manage_units_screen.dart';
import 'host_manage_bookings_screen.dart';

class HostMainNavigation extends StatefulWidget {
  const HostMainNavigation({Key? key}) : super(key: key);

  @override
  _HostMainNavigationState createState() => _HostMainNavigationState();
}

class _HostMainNavigationState extends State<HostMainNavigation> {
  int _page = 0;

  final List<Widget> hostTabs = [
    const HostHomepageScreen(),
    const HostManageUnitsScreen(),
    const HostManageBookingsScreen(),
    const SizedBox(),
  ];

  final GlobalKey<CurvedNavigationBarState> _navKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Crucial for CurvedNavigationBar transparency
      body: hostTabs[_page],
      bottomNavigationBar: CurvedNavigationBar(
        key: _navKey,
        index: _page,
        height: 60,
        backgroundColor: Colors.transparent,
        color: const Color(0xFF007E8F),
        buttonBackgroundColor: const Color(0xFF007E8F),
        animationDuration: const Duration(milliseconds: 300),
        items: <Widget>[
          _navIcon(Icons.dashboard, 0),
          _navIcon(Icons.home_work_outlined, 1),
          _navIcon(Icons.book_online_outlined, 2),
          _navIcon(Icons.logout, 3),
        ],
        onTap: (index) {
          if (index == 3) {
            _showLogoutModal();
            return;
          }
          setState(() => _page = index);
        },
      ),
    );
  }

  Widget _navIcon(IconData icon, int index) {
    bool selected = (_page == index);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 230),
      height: selected ? 60 : 45,
      width: selected ? 60 : 45,
      alignment: Alignment.center,
      child: Icon(icon, size: selected ? 36 : 28, color: Colors.white),
    );
  }

  void _showLogoutModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(color: Colors.black.withOpacity(0.35)),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.30,
            builder: (_, controller) => Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ),
                  const Text("Logout", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  const Text("You will be signed out from the host dashboard.", style: TextStyle(color: Colors.black54)),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        Navigator.pop(context);
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                      child: const Text("Logout", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
