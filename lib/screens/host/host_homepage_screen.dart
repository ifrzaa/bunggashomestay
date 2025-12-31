import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HostHomepageScreen extends StatelessWidget {
  const HostHomepageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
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
                      decoration: BoxDecoration(border: Border.all(color: Colors.white), shape: BoxShape.circle),
                      child: const Icon(Icons.notifications_none, color: Colors.white),
                    )
                  ],
                ),
                const SizedBox(height: 25),

                StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('rooms').snapshots(),
                    builder: (context, snapshot) {
                      final rooms = snapshot.data?.docs ?? [];
                      int avail = rooms.where((d) => d['status'] == 'Available').length;
                      int booked = rooms.where((d) => d['status'] == 'Booked').length;
                      int occupied = rooms.where((d) => d['status'] == 'Occupied').length;

                      return Column(
                        children: [
                          Row(
                            children: [
                              _buildStatCard("Available Units", "$avail", Colors.green),
                              const SizedBox(width: 15),
                              _buildStatCard("Booked Units", "$booked", Colors.orange),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Row(
                            children: [
                              _buildStatCard("Occupied Units", "$occupied", Colors.red),
                              const SizedBox(width: 15),
                              _buildStatCard("All Units", "${rooms.length}", Colors.grey),
                            ],
                          ),
                        ],
                      );
                    }
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                _buildSectionHeader("Recent Units"),
                const SizedBox(height: 10),
                SizedBox(
                  height: 240,
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('rooms').limit(5).snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No units available"));

                      return ListView(
                        scrollDirection: Axis.horizontal,
                        children: snapshot.data!.docs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return _buildUnitCardHorizontal(
                              data['name'] ?? "Homestay",
                              data['bedroomType'] ?? "Standard", // FIXED: Changed 'floor' to 'bedroomType'
                              "RM${data['price'] ?? '0'}",
                              data['imageUrl'] ?? ""
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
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
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Icon(Icons.circle, size: 12, color: dotColor), const SizedBox(width: 8), Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))]),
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
      width: 200, margin: const EdgeInsets.only(right: 15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: imgUrl.isNotEmpty
                ? Image.network(imgUrl, height: 120, width: double.infinity, fit: BoxFit.cover)
                : Container(height: 120, color: Colors.grey[300], child: const Icon(Icons.image, color: Colors.white)),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Row(children: [const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey), Text(" $floor", style: const TextStyle(color: Colors.grey, fontSize: 12))]),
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
