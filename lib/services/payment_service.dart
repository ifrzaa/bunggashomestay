import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class PaymentService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --------------------------------------------------
  // 1. UPLOAD PAYMENT PROOF (Extracting logic from BookingService)
  // Ref: SRS FR-005.2
  // --------------------------------------------------
  Future<String> uploadPaymentProof({
    required String base64Image,
    required String userId,
  }) async {
    try {
      // Convert Base64 string back to bytes
      Uint8List data = base64Decode(base64Image);

      // Create a unique filename
      String fileName = 'payments/${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference ref = _storage.ref().child(fileName);

      // Upload with metadata
      UploadTask task = ref.putData(data, SettableMetadata(contentType: 'image/jpeg'));
      TaskSnapshot snapshot = await task;

      // Return the download URL
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception("Failed to upload payment proof: $e");
    }
  }

  // --------------------------------------------------
  // 2. GENERATE RECEIPT (Placeholder for FR-006)
  // Ref: SRS FR-006.1
  // --------------------------------------------------
  Future<void> generateReceipt(String bookingId) async {
    // In a real app, this would generate a PDF and save it to Storage.
    // For now, we just update the database saying a receipt was requested.
    await _db.collection('bookings').doc(bookingId).update({
      'receiptStatus': 'Generated',
      'receiptGeneratedAt': FieldValue.serverTimestamp(),
    });
  }
}
