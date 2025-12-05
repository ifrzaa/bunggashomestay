import 'package:flutter/material.dart';

class HostHomepageScreen extends StatelessWidget {
  const HostHomepageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Header Section
          Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
            decoration: const BoxDecoration(
              color: Color(0xFF007E8F),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Hey Host 👋", style: TextStyle(color: Colors.white70)),
                        SizedBox(height: 5),
                        Text("Welcome back!", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.notifications_none, color: Colors.white),
                    )
                  ],
                ),
                const SizedBox(height: 25),
                // Stats Grid
                Row(
                  children: [
                    _buildStatCard("Available Units", "54", Colors.green),
                    const SizedBox(width: 15),
                    _buildStatCard("Booked Units", "25", Colors.orange),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    _buildStatCard("Occupied Units", "35", Colors.red),
                    const SizedBox(width: 15),
                    _buildStatCard("All Units", "114", Colors.grey),
                  ],
                ),
              ],
            ),
          ),

          // Content Sections
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                _buildSectionHeader("Available Units"),
                const SizedBox(height: 10),
                SizedBox(
                  height: 240,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildUnitCardHorizontal("Homestay 1.0", "1st Floor", "RM300", "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=300"),
                      _buildUnitCardHorizontal("Homestay 2.0", "2nd Floor", "RM250", "https://images.unsplash.com/photo-1596394516093-501ba68a0ba6?w=300"),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _buildSectionHeader("Booked Units"),
                // Additional lists would go here...
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String count, Color dotColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.circle, size: 12, color: dotColor),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            Text(count, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const Text("View all", style: TextStyle(color: Color(0xFF487C85))),
      ],
    );
  }

  Widget _buildUnitCardHorizontal(String title, String floor, String price, String imgUrl) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: Image.network(imgUrl, height: 120, width: double.infinity, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                    Text(" $floor", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("$price/night", style: const TextStyle(color: Color(0xFF487C85), fontWeight: FontWeight.bold)),
                    const Row(children: [Icon(Icons.star, size: 14, color: Colors.amber), Text("4.8", style: TextStyle(fontSize: 12))])
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}