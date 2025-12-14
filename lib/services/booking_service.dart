import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> createBooking({
    required Map<String, dynamic> room,
    required DateTime checkIn,
    required DateTime checkOut,
    required int nights,
    required int guests,
    required double serviceFee,
    required double totalPrice,
    required String paymentProofBase64,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }

    await _firestore.collection("bookings").add({
      "userId": user.uid,
      "unitId": room["docId"],
      "ownerId": room["ownerId"],
      "unitTitle": room["title"],
      "checkIn": Timestamp.fromDate(checkIn),
      "checkOut": Timestamp.fromDate(checkOut),
      "nights": nights,
      "guests": guests,
      "pricePerNight": room["pricePerNight"],
      "serviceFee": serviceFee,
      "totalPrice": totalPrice,
      "paymentProofBase64": paymentProofBase64,
      "status": "pending",
      "createdAt": FieldValue.serverTimestamp(),
    });
  }
}
