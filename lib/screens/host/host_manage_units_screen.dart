import 'package:flutter/material.dart';

class HostManageUnitsScreen extends StatelessWidget {
  const HostManageUnitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Room", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: const Color(0xFF007E8F),
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: () {},
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
            child: Row(
              children: [
                _buildFilterChip("Sort", icon: Icons.sort),
                const SizedBox(width: 10),
                _buildFilterChip("Price", icon: Icons.keyboard_arrow_down),
                const SizedBox(width: 10),
                _buildFilterChip("Categories", icon: Icons.keyboard_arrow_down),
              ],
            ),
          ),

          // Room List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildRoomCard(
                    "Homestay 1.0",
                    "1st Floor",
                    "RM300",
                    "Standard double room\nNo prepayment",
                    "https://images.unsplash.com/photo-1616594039964-40891a91312b?w=500",
                    "4.8"
                ),
                _buildRoomCard(
                    "Homestay 2.0",
                    "2nd Floor",
                    "RM250",
                    "Deluxe twin room\nFree Breakfast",
                    "https://images.unsplash.com/photo-1560185007-cde436f6a4d0?w=500",
                    "4.2"
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          if (icon != null) ...[const SizedBox(width: 4), Icon(icon, size: 16)],
        ],
      ),
    );
  }

  Widget _buildRoomCard(String title, String floor, String price, String details, String imgUrl, String rating) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Image.network(imgUrl, height: 180, width: double.infinity, fit: BoxFit.cover),
              ),
              Positioned(
                top: 10, right: 10,
                child: const Icon(Icons.favorite_border, color: Colors.white),
              ),
              Positioned(
                bottom: 10, right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.orange.shade300, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [Text(rating, style: const TextStyle(color: Colors.white, fontSize: 12)), const Icon(Icons.star, color: Colors.white, size: 12)],
                  ),
                ),
              ),
              Positioned(
                bottom: 10, left: 10,
                child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20, shadows: [Shadow(color: Colors.black, blurRadius: 10)])),
              )
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(floor, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(details, style: const TextStyle(color: Colors.black87, fontSize: 13, height: 1.5)),
                    Text(price, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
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