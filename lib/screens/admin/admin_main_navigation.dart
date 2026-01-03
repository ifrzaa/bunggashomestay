import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'admin_home_screen.dart';
import 'admin_report_screen.dart';
import 'admin_notification_screen.dart';

class AdminMainNavigation extends StatefulWidget {
  const AdminMainNavigation({super.key});

  @override
  State<AdminMainNavigation> createState() => _AdminMainNavigationState();
}

class _AdminMainNavigationState extends State<AdminMainNavigation> {
  int _page = 0;

  // CORRECTED: The list now has 3 items matching the first 3 icons
  final List<Widget> adminTabs = [
    const AdminHomeScreen(),        // Index 0: Dashboard
    const AdminReportScreen(),      // Index 1: Reports
    const AdminNotificationScreen(), // Index 2: Notifications
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      // body will now correctly load index 0, 1, or 2
      body: adminTabs[_page],
      bottomNavigationBar: CurvedNavigationBar(
        height: 60,
        index: _page,
        backgroundColor: Colors.transparent,
        color: const Color(0xFF007E8F),
        buttonBackgroundColor: const Color(0xFF007E8F),
        animationDuration: const Duration(milliseconds: 300),
        items: const <Widget>[
          Icon(Icons.dashboard_outlined, size: 30, color: Colors.white), // index 0
          Icon(Icons.insert_chart_outlined, size: 30, color: Colors.white), // index 1
          Icon(Icons.notifications_none, size: 30, color: Colors.white), // index 2
          Icon(Icons.logout, size: 30, color: Colors.white), // index 3
        ],
        onTap: (index) {
          // If Logout is pressed (index 3), don't change the page, just show modal
          if (index == 3) {
            _showLogoutModal();
            return;
          }
          setState(() => _page = index);
        },
      ),
    );
  }

  void _showLogoutModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Stack(
          children: [
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(color: Colors.black.withOpacity(0.35)),
            ),
            Container(
              padding: const EdgeInsets.all(24),
              margin: const EdgeInsets.only(top: 400),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Logout", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  const Text(
                    "Your profile information will be saved to make things easier when you return. See you again!",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                      child: const Text("Logout", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
