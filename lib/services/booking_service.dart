import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';
// Import the Payment Service
import 'payment_service.dart';
//Utils import
import '/utils/notification_helper.dart';

class BookingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Initialize Payment Service
  final PaymentService _paymentService = PaymentService();

  // --------------------------------------------------
  // 1. CORE LOGIC: PREVENT DOUBLE BOOKINGS
  // --------------------------------------------------
  Future<bool> checkAvailability(String unitId, DateTime checkIn, DateTime checkOut) async {
    final snapshot = await _db.collection('bookings')
        .where('unitId', isEqualTo: unitId)
        .where('status', whereIn: ['Pending', 'Confirmed', 'Approved'])
        .get();

    for (var doc in snapshot.docs) {
      DateTime existingStart = (doc['checkIn'] as Timestamp).toDate();
      DateTime existingEnd = (doc['checkOut'] as Timestamp).toDate();

      if (checkIn.isBefore(existingEnd) && checkOut.isAfter(existingStart)) {
        return false;
      }
    }
    return true;
  }

  // --------------------------------------------------
  // 2. CREATE BOOKING
  // --------------------------------------------------
  // Helper to generate a random 8-digit ID
  String _generateShortId() {
    var r = Random();
    // Generates a number between 10,000,000 and 99,999,999
    return (r.nextInt(90000000) + 10000000).toString();
  }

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
    // Generate the short ID
    String shortId = _generateShortId();
    if (user == null) throw Exception("User not logged in");

    String unitId = room['docId'];
    String hostId = room['hostId'] ?? room['ownerId'] ?? '';

    // A. Availability Check
    bool isAvailable = await checkAvailability(unitId, checkIn, checkOut);
    if (!isAvailable) throw Exception("Dates no longer available!");

    // -------------------------------------------------------
    // B. Upload Proof (Delegated to PaymentService)
    // -------------------------------------------------------
    String proofUrl = await _paymentService.uploadPaymentProof(
      base64Image: paymentProofBase64,
      userId: user.uid,
    );

    // C. Save to Firestore
    await _db.collection('bookings').add({
      'userId': user.uid,
      'customerId': user.uid,
      'customerEmail': user.email,
      'hostId': hostId,
      'unitId': unitId,
      'bookingIdDisplay': shortId,
      'unitTitle': room['title'],
      'unitFloor': room['floor'] ?? '-',
      'unitBedroom': room['bedroom'] ?? '-',
      'unitBath': room['bath'] ?? '-',
      'unitSize': room['sqroot'] ?? '-',
      'pricePerNight': room['pricePerNight'] ?? 0,
      'unitImage': room['imageUrl'] ?? room['imageThumb']?[0] ?? '',
      'checkIn': Timestamp.fromDate(checkIn),
      'checkOut': Timestamp.fromDate(checkOut),
      'nights': nights,
      'guests': guests,
      'serviceFee': serviceFee,
      'totalPrice': totalPrice,
      'paymentProofUrl': proofUrl,
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // --------------------------------------------------
  // 3. READ BOOKINGS (User Side)
  // --------------------------------------------------
  Stream<QuerySnapshot> streamUserBookings() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();

    return _db.collection('bookings')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // --------------------------------------------------
  // 4. HOST FUNCTIONS (Host Side)
  // --------------------------------------------------
  Stream<QuerySnapshot> streamHostBookings(String status) {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();

    return _db.collection('bookings')
        .where('hostId', isEqualTo: user.uid)
        .where('status', isEqualTo: status)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // FOR MEMBER 5 SUPPORT
  Future<void> updateBookingStatus(String bookingId, String newStatus) async {
    await _db.collection('bookings').doc(bookingId).update({
      'status': newStatus,
    });

    // ---------------------------------------------------------
    // INTEGRATION POINT FOR MEMBER 5 (NOTIFICATIONS)
    // ---------------------------------------------------------
    // TODO: Member 5, insert your FCM Send Notification function here.
    // Example: sendNotificationToUser(userId, "Your booking is $newStatus");
    print("Backend: Booking $bookingId status updated to $newStatus. Ready for notification.");
  }

  // --------------------------------------------------
  // 5. ADMIN FUNCTIONS
  // --------------------------------------------------
  Stream<QuerySnapshot> streamAllBookings() {
    return _db.collection('bookings')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }


}
