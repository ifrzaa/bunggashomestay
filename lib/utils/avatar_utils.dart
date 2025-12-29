import 'package:flutter/material.dart';

class AvatarUtils {
  static const Map<String, String> styles = {
    "Illustration": "personas",
    "Cartoon": "avataaars",
    "Robot": "bottts",
    "Pixel": "identicon",
    "Initials": "initials",
  };

  static String generateUrl({required String style, required String seed}) {
    final safeSeed = Uri.encodeComponent(seed);
    return "https://api.dicebear.com/7.x/$style/png?seed=$safeSeed";
  }

  static String getLabelFromStyle(String apiStyle) {
    return styles.entries
        .firstWhere(
          (e) => e.value == apiStyle,
      orElse: () => const MapEntry("Illustration", "personas"),
    )
        .key;
  }
}