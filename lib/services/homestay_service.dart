import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomestayService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --------------------------------------------------
  // UNITS
  // --------------------------------------------------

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

  // --------------------------------------------------
  // FAVORITES
  // --------------------------------------------------

  /// Stream user's favorite units
  Stream<QuerySnapshot> streamFavorites() {
    final user = _auth.currentUser;
    if (user == null) {
      return const Stream.empty();
    }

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

  /// Toggle favorite (add / remove)
  Future<bool> toggleFavorite({
    required Map<String, dynamic> room,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    final uid = user.uid;
    final unitDocId = room["docId"];

    if (unitDocId == null) {
      throw Exception("Unit docId is null");
    }

    final favRef = _firestore
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(unitDocId);

    final snapshot = await favRef.get();

    if (snapshot.exists) {
      await favRef.delete();
      return false; // now NOT favorite
    } else {
      await favRef.set({
        "unitDocId": unitDocId,
        "title": room["title"],
        "location": room["location"],
        "pricePerNight": room["pricePerNight"],
        "rating": room["rating"],
        "thumbnail": room["imageThumb"]?[0] ?? "",
        "savedAt": FieldValue.serverTimestamp(),
      });
      return true; // now favorite
    }
  }
}
