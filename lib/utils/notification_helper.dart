import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> sendNotification({
  required String userId, // The receiver's ID
  required String title,
  required String body,
  required String type, // 'booking', 'offer', 'review', 'cancellation'
  String? imageUrl,
}) async {
  try {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .add({
      'title': title,
      'body': body,
      'timestamp': FieldValue.serverTimestamp(),
      'type': type,
      'isRead': false,
      'imageUrl': imageUrl ?? "https://your-default-logo.png",
    });
    // Note: To send a real PUSH notification to the device tray,
    // you typically need a Cloud Function that listens to this Firestore
    // creation and sends the FCM message.
  } catch (e) {
    print("Error sending notification: $e");
  }
}