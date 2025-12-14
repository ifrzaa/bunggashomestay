import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryTeal = Color(0xFF0E8B9D);
  static const Color darkBackground = Color(0xFF2C2C2C);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color white = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF333333);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color gold = Color(0xFFDAA520);
}

class AppTextStyles {
  static const TextStyle heading = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 14,
    color: AppColors.white,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static const TextStyle inputLabel = TextStyle(
    fontSize: 14,
    color: AppColors.textDark,
  );
}

class AppImages {
  static const String logo = 'assets/images/bunggaslogo.png';
}

class AppStrings {
  static const String appName = 'Bunggas Homestay';
  static const String loginTitle = 'Sign in to your\nAccount';
  static const String loginSubtitle = 'Enter your email and password to log in';
  static const String registerTitle = 'Register your Account';
  static const String registerSubtitle = 'Already have an Account?';
  static const String continueWithGoogle = 'Continue with Google';
  static const String signUpWithGoogle = 'Sign up with Google';
  static const String orLoginWith = 'Or login with';
  static const String forgotPassword = 'Forgot Password ?';
  static const String rememberMe = 'Remember me';
  static const String logIn = 'Log In';
  static const String register = 'Register';
  static const String dontHaveAccount = "Don't have an account?";
  static const String signUp = 'Sign Up';
  static const String logInText = 'Log In';

  // Home Page
  static const String letsStartYourJourney = "Let's start your journey!";
  static const String date = 'Date';
  static const String selectDate = 'Select Date';
  static const String guest = 'Guest';
  static const String addGuest = 'Add guest';
  static const String search = 'Search';
  static const String browseOurRoom = 'Browse our room';
  static const String viewAll = 'View all';
  static const String home = 'Home';
  static const String aiChatbot = 'AI Chatbot';
  static const String bookings = 'Bookings';
  static const String profile = 'Profile';
  static const String perNight = '/night';
}