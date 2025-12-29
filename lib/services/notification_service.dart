import 'package:firebase_messaging/firebase_messaging.dart';

// 1. TOP-LEVEL FUNCTION (Must be outside the class)
// This handles messages when the app is completely closed or in the background
Future<void> handleBackgroundMessage(RemoteMessage message) async {
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
  print('Payload: ${message.data}');
}

class NotificationService {
  final _firebaseMessaging = FirebaseMessaging.instance;

  // 2. INITIALIZE NOTIFICATIONS
  Future<void> initNotifications() async {
    // A. Request Permission (Required for iOS/Android 13+)
    await _firebaseMessaging.requestPermission();

    // B. Get the "Address" of this specific phone (FCM Token)
    // You need this token to send a test message from the Firebase Console
    final fCMToken = await _firebaseMessaging.getToken();

    print('=======================================');
    print('NOTIFICATION TOKEN: $fCMToken');
    print('=======================================');

    // C. Setup Background Handler
    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);

    // Handle Foreground Messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        print('Foreground Message Received: ${message.notification?.title}');
      }
    });
  }
}
