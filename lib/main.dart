import 'package:bunggashomestay/screens/host/host_main_navigation.dart';
import 'package:bunggashomestay/screens/user/main_navigation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';


import 'package:flutter/services.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/user/user_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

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
      },
    );
  }
}
