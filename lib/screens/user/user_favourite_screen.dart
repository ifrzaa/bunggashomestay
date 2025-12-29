import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Service import
import '/services/homestay_service.dart';
// Widgets import
import '/widgets/unit_widgets.dart';
// Screen Import
import 'user_unit_details.dart';
// Utils Import (Don't forget this!)
import '/utils/language_helper.dart';

class FavoritesScreen extends StatelessWidget {
  FavoritesScreen({super.key});
  final HomestayService _homestayService = HomestayService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      // Also wrap this in ListenableBuilder so the message translates immediately
      return ListenableBuilder(
        listenable: languageLogic,
        builder: (context, child) {
          return Scaffold(
            body: Center(
              child: Text(languageLogic.translate('please_login')), // Integrated
            ),
          );
        },
      );
    }

    // Wrap the main UI in ListenableBuilder to listen for language changes
    return ListenableBuilder(
      listenable: languageLogic,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              languageLogic.translate('favorite'), // Integrated (uses existing key)
              style: const TextStyle(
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
                return Center(
                  child: Text(
                    languageLogic.translate('no_favorites'), // Integrated
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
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

                  final cardData = {
                    ...data,
                    "imageUrl": data["thumbnail"],
                    "floor": data["floor"],
                    "title": data["title"],
                  };

                  return UnitCard(
                    room: cardData,
                    onTap: () async {
                      try {
                        final unitDocId = data["unitDocId"];
                        final unitSnap = await _homestayService.getUnitById(unitDocId);

                        if (!context.mounted) return;

                        if (!unitSnap.exists) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(languageLogic.translate('unit_not_found')), // Integrated
                            ),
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
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}