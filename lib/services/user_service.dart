import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Helper for DiceBear API
  String getDiceBearUrl({required String style, required String seed}) {
    final safeSeed = Uri.encodeComponent(seed);
    return "https://api.dicebear.com/7.x/$style/png?seed=$safeSeed";
  }

  bool get isGoogleUser {
    final user = _auth.currentUser;
    if (user == null) return false;
    return user.providerData.any((p) => p.providerId == 'google.com');
  }

  // Fetch current user data
  Future<Map<String, dynamic>> fetchUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("No user logged in");

    final doc = await _firestore.collection('users').doc(user.uid).get();
    var data = doc.data() ?? {};

    // Default Avatar Logic
    final loadedAvatarStyle = data["avatarStyle"] ?? "personas";
    final loadedAvatarSeed = data["avatarSeed"] ?? user.uid;
    String generatedPhotoUrl = data["photoUrl"] ??
        getDiceBearUrl(style: loadedAvatarStyle, seed: loadedAvatarSeed);

    // If photoUrl was missing in DB, update it now (Self-healing data)
    if ((data["photoUrl"] ?? "").toString().isEmpty) {
      await updateUserFields({
        "avatarStyle": loadedAvatarStyle,
        "avatarSeed": loadedAvatarSeed,
        "photoUrl": generatedPhotoUrl,
      });
    }

    // Merge auth data if missing in Firestore
    return {
      ...data,
      "email": data["email"] ?? user.email ?? "",
      "photoUrl": generatedPhotoUrl,
      "avatarStyle": loadedAvatarStyle,
      "avatarSeed": loadedAvatarSeed,
    };
  }

  // Update generic fields
  Future<void> updateUserFields(Map<String, dynamic> data) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _firestore.collection('users').doc(uid).update(data);
  }

  // Update Password
  Future<void> updatePassword(String currentPassword, String newPassword) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );

    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  // Update Email
  Future<void> updateEmail(String newEmail, String currentPassword) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Re-auth required for security sensitive operations
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );

    await user.reauthenticateWithCredential(credential);
    await user.verifyBeforeUpdateEmail(newEmail);
  }
}