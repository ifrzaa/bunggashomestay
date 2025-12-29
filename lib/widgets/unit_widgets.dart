import 'package:flutter/material.dart';
// Import the detail screen so navigation works inside the card
import '../screens/user/user_unit_details.dart'; // Update this path if necessary

// ------------------------------------------------------
// WIDGET 1: FILTER CHIP
// ------------------------------------------------------
class CustomFilterChip extends StatelessWidget {
  final String label;
  final bool isDropdown;
  final IconData? icon;
  final VoidCallback onTap;

  const CustomFilterChip({
    super.key,
    required this.label,
    required this.onTap,
    this.isDropdown = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: Colors.black87),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            if (isDropdown) ...[
              const SizedBox(width: 6),
              const Icon(Icons.keyboard_arrow_down_rounded,
                  size: 18, color: Colors.black87),
            ],
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------
// WIDGET 2: UNIT / ROOM CARD
// ------------------------------------------------------
class UnitCard extends StatelessWidget {
  final Map<String, dynamic> room;
  final VoidCallback? onTap;

  const UnitCard({super.key, required this.room, this.onTap});

  @override
  Widget build(BuildContext context) {
    final img = room["imageUrl"] ?? "";
    final name = room["title"] ?? "Unnamed Room";
    final floor = room["floor"] ?? "Unknown Floor";
    final price = room["pricePerNight"]?.toString() ?? "0";
    final rating = room["rating"]?.toString() ?? "0";

    return GestureDetector(
      onTap: onTap ?? () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UserUnitDetailScreen(room: room),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(20)),
              child: Image.network(
                img,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 180,
                  color: Colors.grey.shade300,
                  child: const Center(child: Icon(Icons.image_not_supported)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.place, size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(floor, style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        "RM$price / night",
                        style: const TextStyle(
                            fontSize: 16,
                            color: Colors.teal,
                            fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      Text(rating),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}