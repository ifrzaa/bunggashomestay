import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryTeal = Color(0xFF0E8B9D);
  static const Color darkBackground = Color(0xFF2C2C2C);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color white = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF333333);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color gold = Color(0xFFDAA520);

  //Home Screen
  static const Color primaryDark = Color(0xFF006D77);
  static const Color primaryLight = Color(0xFF007E8F);
  static const Color homeBackground = Color(0xFFFAFAFA); // Off-white
  static const Color inputBackground = Color(0xFFF6F8FA); // Cool grey
  static const Color shadowColor = Color(0xFF007E8F); // Used with opacity
  static const Color ratingStar = Colors.amber;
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

  //Home
  static const TextStyle homeHeroTitle = TextStyle(
    fontSize: 32,
    height: 1.1,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: Colors.black87,
  );

  static const TextStyle priceText = TextStyle(
    fontSize: 18,
    color: AppColors.primaryLight,
    fontWeight: FontWeight.w800,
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
  static const String hello = "Hello";
  static const String homeTitle = "Find your\nperfect stay";
  static const String selectDates = "Select Dates";
  static const String guestsLabel = "guests";
  static const String searchBtn = "Search Now";
  static const String dateError = "Please select check-in and check-out dates";
  static const String exploreUnits = "Explore Units";
  static const String viewAll = "View all";
  static const String noRooms = "No rooms available yet";
  static const String currencySymbol = "RM";
  static const String perNight = "/night";
}