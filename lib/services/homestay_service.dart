import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class HomestayService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ==================================================
  // PART A: USER READ LOGIC (For Member 2 Screens)
  // ==================================================

  /// Stream limited units (Home screen)
  Stream<QuerySnapshot> streamUnits({int? limit}) {
    Query query = _firestore.collection('units');
    if (limit != null) {
      query = query.limit(limit);
    }
    return query.snapshots();
  }

  /// Get all units once (View All screen)
  Future<QuerySnapshot> fetchAllUnits() {
    return _firestore.collection('units').get();
  }

  /// Get single unit by ID (Favorites → Details)
  Future<DocumentSnapshot> getUnitById(String unitId) {
    return _firestore.collection('units').doc(unitId).get();
  }

  /// Stream user's favorite units
  Stream<QuerySnapshot> streamFavorites() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .orderBy('savedAt', descending: true)
        .snapshots();
  }

  /// Check if unit is favorited
  Future<bool> isFavorite(String unitId) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(unitId)
        .get();

    return doc.exists;
  }

  /// Toggle favorite status
  Future<bool> toggleFavorite({required Map<String, dynamic> room}) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    final uid = user.uid;
    final unitDocId = room["docId"];
    if (unitDocId == null) throw Exception("Unit docId is null");

    final favRef = _firestore.collection('users').doc(uid).collection('favorites').doc(unitDocId);
    final snapshot = await favRef.get();

    if (snapshot.exists) {
      await favRef.delete();
      return false; // Removed from favorites
    } else {
      await favRef.set({
        "unitDocId": unitDocId,
        "title": room["title"],
        "floor": room["floor"],
        "pricePerNight": room["pricePerNight"],
        "rating": room["rating"],
        "thumbnail": room["imageThumb"]?[0] ?? "",
        "savedAt": FieldValue.serverTimestamp(),
      });
      return true; // Added to favorites
    }
  }

  // ==================================================
  // PART B: HOST WRITE LOGIC (CRUD for Member 3)
  // ==================================================

  /// Add New Unit (For Host Dashboard)
  Future<void> addUnit({
    required String title,
    required String description,
    required double pricePerNight,
    required String floor,
    required List<String> facilities,
    required List<File> images,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("Host not logged in");

    // 1. Upload Images to Storage
    List<String> imageUrls = [];
    for (var image in images) {
      String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      Reference ref = _storage.ref().child('unit_images/$fileName');
      await ref.putFile(image);
      imageUrls.add(await ref.getDownloadURL());
    }

    // 2. Save to Database (Using Member 2's field names)
    await _firestore.collection('units').add({
      'hostId': user.uid,
      'ownerId': user.uid,
      'title': title,
      'description': description,
      'pricePerNight': pricePerNight,
      'floor': floor,
      'facilities': facilities,
      'imageThumb': imageUrls,
      'rating': 0.0,
      'reviews': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Get ONLY Host's Units (For "My Units" Screen)
  Stream<QuerySnapshot> getHostUnits() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();

    return _firestore
        .collection('units')
        .where('hostId', isEqualTo: user.uid)
        .snapshots();
  }

  /// Update Unit (Edit)
  Future<void> updateUnit(String unitId, Map<String, dynamic> data) async {
    await _firestore.collection('units').doc(unitId).update(data);
  }

  /// Delete Unit
  Future<void> deleteUnit(String unitId) async {
    await _firestore.collection('units').doc(unitId).delete();
  }

  // ==================================================
  // PART C: API SUPPORT FOR MEMBER 5 (AI Chatbot)
  // ==================================================

  /// Formats all unit data into a text summary for the AI to read.
  Future<String> getUnitsForAI() async {
    try {
      final snapshot = await _firestore.collection('units').get();

      if (snapshot.docs.isEmpty) {
        return "System Info: No homestays are currently listed.";
      }

      StringBuffer sb = StringBuffer();
      sb.writeln("System Info: Here is the list of available homestays:");

      for (var doc in snapshot.docs) {
        final data = doc.data();
        // Extract key info safely
        String title = data['title'] ?? 'Unknown Homestay';
        double price = (data['pricePerNight'] ?? 0).toDouble();
        String loc = data['floor'] ?? 'Unknown floor';

        sb.writeln("- Name: $title");
        sb.writeln("  Price: RM$price per night");
        sb.writeln("  Floor: $loc");
        sb.writeln("  ID: ${doc.id}"); // ID helps AI suggest bookings
        sb.writeln("---");
      }

      return sb.toString();
    } catch (e) {
      return "System Info: Error retrieving homestay data for AI.";
    }
  }

  // ==================================================
  // PART D: REVIEWS SYSTEM
  // ==================================================

  /// Stream reviews for a specific unit
  Stream<QuerySnapshot> streamReviews(String unitId) {
    return _firestore
        .collection('units')
        .doc(unitId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Add a review and update the Unit's average rating
  Future<void> addReview({
    required String unitId,
    required double rating,
    required String comment,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User must be logged in to review");

    final unitRef = _firestore.collection('units').doc(unitId);
    final reviewRef = unitRef.collection('reviews').doc();

    // Use a transaction to ensure rating math is atomic and accurate
    await _firestore.runTransaction((transaction) async {
      final unitSnapshot = await transaction.get(unitRef);
      if (!unitSnapshot.exists) throw Exception("Unit does not exist");

      final data = unitSnapshot.data() as Map<String, dynamic>;

      // Get current stats
      double currentRating = (data['rating'] ?? 0.0).toDouble();
      int currentReviews = (data['reviews'] ?? 0).toInt();

      // Calculate new stats
      // Formula: ((OldRating * OldCount) + NewRating) / (OldCount + 1)
      double newTotalScore = (currentRating * currentReviews) + rating;
      int newReviewsCount = currentReviews + 1;
      double newAverage = newTotalScore / newReviewsCount;

      // 1. Create the Review Document
      transaction.set(reviewRef, {
        'unitId': unitId,
        'userId': user.uid,
        'userName': user.displayName ?? "Guest User",
        'userImage': user.photoURL ?? "",
        'rating': rating,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 2. Update the Unit Document stats
      transaction.update(unitRef, {
        'rating': double.parse(newAverage.toStringAsFixed(1)), // Keep 1 decimal
        'reviews': newReviewsCount,
      });
    });
  }
}
