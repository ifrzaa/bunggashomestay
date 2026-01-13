import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Service Import
import 'services/notification_service.dart';

// Screen Imports
import 'splash_screen.dart'; //
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/user/main_navigation.dart';
import 'screens/host/host_main_navigation.dart';
import 'screens/admin/admin_main_navigation.dart';

// Language Helper
import 'utils/language_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp();
  await NotificationService().initNotifications();
  await initializeDateFormatting(null, null);

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: languageLogic,
      builder: (context, child) {
        return MaterialApp(
          title: 'Bunggas Homestay',
          debugShowCheckedModeBanner: false,
          locale: languageLogic.currentLocale,
          theme: ThemeData(
            primarySwatch: Colors.teal,
            fontFamily: 'Roboto',
          ),

          // 2. CHANGE INITIAL ROUTE TO SPLASH
          initialRoute: '/splash',

          routes: {
            // 3. REGISTER THE SPLASH ROUTE
            '/splash': (context) => const SplashScreen(),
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