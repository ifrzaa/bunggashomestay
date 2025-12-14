import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Service import
import '/services/homestay_service.dart';
//Screen Import
import 'user_unit_details.dart';


class FavoritesScreen extends StatelessWidget {
  FavoritesScreen({super.key});
  final HomestayService _homestayService = HomestayService();


  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;


    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Please log in first")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Favorites",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: _homestayService.streamFavorites(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No favorites added yet ❤️",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final favDocs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: favDocs.length,
            itemBuilder: (context, index) {
              final doc = favDocs[index];
              final data = doc.data() as Map<String, dynamic>;

              return _favoriteCard(context, data);
            },
          );
        },
      ),
    );
  }

  Widget _favoriteCard( BuildContext context,
      Map<String, dynamic> room,
      ) {
    String img = room["thumbnail"] ?? "";
    String name = room["title"] ?? "Unnamed Room";
    String floor = room["location"] ?? "";
    String price = room["pricePerNight"].toString();
    String rating = room["rating"].toString();

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () async {
        try {
          final unitDocId = room["unitDocId"];

          final unitSnap = await _homestayService.getUnitById(unitDocId);

          if (!unitSnap.exists) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("This unit no longer exists")),
            );
            return;
          }

          final unitData = unitSnap.data() as Map<String, dynamic>;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UserUnitDetailScreen(
                room: {
                  "docId": unitSnap.id,
                  ...unitData,
                },
              ),
            ),
          );
        } catch (e) {
          debugPrint("Failed to open unit: $e");
        }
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
            // IMAGE
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              child: Image.network(
                img,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 180,
                  color: Colors.grey[300],
                  alignment: Alignment.center,
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
            ),

            // DETAILS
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
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      Text(rating),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
