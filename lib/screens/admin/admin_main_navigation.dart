import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
// 1. ADD THIS IMPORT
import 'package:intl/date_symbol_data_local.dart';

// Service Import
import 'services/notification_service.dart';

// Screen Imports
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/user/main_navigation.dart';
import 'screens/host/host_main_navigation.dart';
import 'screens/admin/admin_main_navigation.dart';

// Language Helper
import 'utils/language_helper.dart'; // Import your language helper

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService().initNotifications();

  // 2. INITIALIZE DATE FORMATTING (Fixes the error)
  // Passing null initializes all available locales
  await initializeDateFormatting(null, null);

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 3. Wrap MaterialApp in ListenableBuilder to listen to language changes
    return ListenableBuilder(
      listenable: languageLogic,
      builder: (context, child) {
        return MaterialApp(
          title: 'Bunggas Homestay',
          debugShowCheckedModeBanner: false,

          // 4. Pass the current locale from your helper
          locale: languageLogic.currentLocale,

          theme: ThemeData(
            primarySwatch: Colors.teal,
            fontFamily: 'Roboto',
          ),
          initialRoute: '/login',
          routes: {
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/userHome': (context) => const MainNavigation(),
            '/hostHome': (context) => const HostMainNavigation(),
            '/adminHome': (context) => const AdminMainNavigation(),
          },
        );
      },
    );
  }
}
