import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';

// 1. Service Import (For Cloud Messaging)
import 'services/notification_service.dart';

// 2. Screen Imports
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/user/main_navigation.dart';
import 'screens/host/host_main_navigation.dart';
import 'screens/admin/admin_main_navigation.dart';

void main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize Notifications (The new part for Responsibility 7)
  await NotificationService().initNotifications();

  // Set System UI Mode
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Run the App
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bunggas Homestay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        fontFamily: 'Roboto',
      ),

      // Set initial screen
      initialRoute: '/login',

      // Define all named routes here
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/userHome': (context) => const MainNavigation(),
        '/hostHome': (context) => const HostMainNavigation(),
        '/adminHome': (context) => const AdminMainNavigation(),
      },
    );
  }
}
