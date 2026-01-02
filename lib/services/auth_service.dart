import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Hardcoded Admin accounts
  final List<String> _adminEmails = [
    "admin@bunggas.com",
  ];

  // Hardcoded host accounts
  final List<String> _hostEmails = [
    "host@bunggas.com",
  ];

  // Determine role based on email
  String _getRoleFromEmail(String email) {
    String cleanEmail = email.trim().toLowerCase();
    if (_adminEmails.contains(cleanEmail)) return 'admin';
    if (_hostEmails.contains(cleanEmail)) return 'host';
    return 'user';
  }

  // DiceBear Helper
  String diceBearUrl({required String style, required String seed}) {
    final safeSeed = Uri.encodeComponent(seed);
    return "https://api.dicebear.com/7.x/$style/png?seed=$safeSeed";
  }

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // =========================================================
  // 1. SIGN IN
  // =========================================================
  Future<Map<String, dynamic>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Check role based on email list
      String role = _getRoleFromEmail(email);

      return {
        'success': true,
        'user': userCredential.user,
        'role': role,
        'message': 'Login successful'
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': _getErrorMessage(e.code),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred',
      };
    }
  }
// =========================================================
// 2. REGISTER
// =========================================================
  Future<Map<String, dynamic>> registerWithEmail({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required DateTime dateOfBirth,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = userCredential.user!.uid;
      const String avatarStyle = "personas";
      final String avatarSeed = uid;
      final String photoUrl = diceBearUrl(style: avatarStyle, seed: avatarSeed);
      String role = _getRoleFromEmail(email);

      // Create the map manually to include the Server Timestamp
      Map<String, dynamic> userData = {
        'uid': uid,
        'email': email.trim(),
        'firstName': firstName,
        'lastName': lastName,
        'phoneNumber': phoneNumber,
        'dateOfBirth': dateOfBirth,
        'avatarStyle': avatarStyle,
        'avatarSeed': avatarSeed,
        'photoUrl': photoUrl,
        'role': role,
        // THE FIX: Use FieldValue.serverTimestamp() instead of DateTime.now()
        'createdAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('users').doc(uid).set(userData);

      return {
        'success': true,
        'user': userCredential.user,
        'role': role,
        'message': 'Registration successful'
      };
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _getErrorMessage(e.code)};
    } catch (e) {
      return {'success': false, 'message': 'An unexpected error occurred'};
    }
  }

// =========================================================
// 3. GOOGLE SIGN IN
// =========================================================
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return {'success': false, 'message': 'Cancelled'};

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(credential);
      final uid = userCredential.user!.uid;
      final email = userCredential.user!.email ?? '';

      final userDoc = await _firestore.collection('users').doc(uid).get();
      String role = 'user';

      if (!userDoc.exists) {
        const String avatarStyle = "personas";
        final String avatarSeed = uid;
        final String photoUrl = diceBearUrl(style: avatarStyle, seed: avatarSeed);
        role = _getRoleFromEmail(email);

        Map<String, dynamic> userData = {
          'uid': uid,
          'email': email,
          'firstName': userCredential.user!.displayName?.split(' ').first ?? '',
          'lastName': userCredential.user!.displayName?.split(' ').last ?? '',
          'phoneNumber': userCredential.user!.phoneNumber ?? '',
          'dateOfBirth': DateTime.now(), // Default for Google users
          'avatarStyle': avatarStyle,
          'avatarSeed': avatarSeed,
          'photoUrl': photoUrl,
          'role': role,
          // THE FIX: Add server timestamp for Google signups too
          'createdAt': FieldValue.serverTimestamp(),
        };

        await _firestore.collection('users').doc(uid).set(userData);
      } else {
        role = userDoc.data()?['role'] ?? 'user';
      }

      return {'success': true, 'user': userCredential.user, 'role': role, 'message': 'Success'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to sign in with Google'};
    }
  }
  // =========================================================
  // 4. HELPER: GET CURRENT USER ROLE
  // =========================================================
  Future<String> getCurrentUserRole() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return doc.data()?['role'] ?? 'user';
      }
    }
    return 'user';
  }

  // Reset password
  Future<Map<String, dynamic>> resetPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return {'success': true, 'message': 'Password reset email sent'};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _getErrorMessage(e.code)};
    } catch (e) {
      return {'success': false, 'message': 'Failed to send password reset email'};
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  String _getErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found': return 'No user found with this email';
      case 'wrong-password': return 'Incorrect password';
      case 'email-already-in-use': return 'An account already exists with this email';
      case 'invalid-email': return 'Invalid email address';
      case 'weak-password': return 'Password should be at least 6 characters';
      case 'user-disabled': return 'This account has been disabled';
      default: return 'An error occurred. Please try again';
    }
  }

// =========================================================
  // ADDED: ADMIN USER MANAGEMENT FUNCTIONS
  // =========================================================

  /// Permanently deletes a user document from Firestore
  Future<Map<String, dynamic>> deleteUserFirestore(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).delete();
      return {'success': true, 'message': 'User deleted from records'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to delete user: $e'};
    }
  }

  /// Manually syncs or repairs a user record in Firestore
  Future<void> syncUserToFirestore({
    required String uid,
    required String email,
    required String firstName,
    required String lastName,
  }) async {
    String role = _getRoleFromEmail(email);

    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Updates existing user details in the Firestore 'users' collection
  Future<Map<String, dynamic>> updateUserDetails(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
      return {'success': true, 'message': 'User details updated'};
    } catch (e) {
      return {'success': false, 'message': 'Update failed: $e'};
    }
  }

  // INSERT THE NEW CODE BELOW THIS LINE:
  // =========================================================
  // 5. HELPER: SAVE USER DATA
  // =========================================================
  /// Function inside your AuthService to save user data
  Future<void> saveUserData({
    required String uid,
    required String email,
    required String firstName,
    required String lastName,
    required String role, // 'user', 'host', or 'admin'
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(), // Automatically sets the date
    });
  }

  // INSERT THE NEW CODE BELOW THIS LINE
  // =========================================================
  // 6. HELPER: SYNC MISSING USER
  // =========================================================
  // ... (Keep all your existing code above exactly as it is)

  /// This function allows you to manually create Firestore records for users already in Auth.
  /// It creates the 'bridge' document to ensure users appear in the Admin list.
  Future<void> syncMissingUser({
    required String uid,
    required String email,
    required String firstName,
    required String lastName,
    required String role, // 'user', 'host', or 'admin'
  }) async {
    // This creates the 'bridge' document in Firestore
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)); // merge: true prevents overwriting existing data
  }
// =========================================================
  // 7. HELPER: SYNC ALL EXISTING USERS (BULK SYNC)
  // =========================================================
  Future<void> syncAllExistingUsers({
    required List<Map<String, String>> usersToSync,
  }) async {
    for (var user in usersToSync) {
      await _firestore.collection('users').doc(user['uid']).set({
        'uid': user['uid'],
        'email': user['email'],
        'firstName': user['firstName'] ?? 'New',
        'lastName': user['lastName'] ?? 'Customer',
        'role': _getRoleFromEmail(user['email'] ?? ''),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  // =========================================================
  // 8. HELPER: RUN BULK SYNC FROM SCREENSHOT
  // =========================================================

  Future<void> runBulkSyncFromScreenshot() async {
    // Exact UIDs and Emails from your Firebase Authentication screenshot
    List<Map<String, String>> usersToFix = [
      {'uid': 'CP1O3iain5OPMSJ6YQVrlBq8m0j2', 'email': 'rabaisherlyn@gmail.com', 'f': 'Sherlyn', 'l': 'Rabai'},
      {'uid': 'cTgT8BJGX8coiwdWEAvNdSFX3Oq1', 'email': 'rabaitest@gmail.com', 'f': 'Rabai', 'l': 'Test'},
      {'uid': 'WoCtSpXvrRcyLHUlWGDf6s80QWf1', 'email': 'chelseamayahskd@gmail.com', 'f': 'Chelsea', 'l': 'Mayah'},
      {'uid': 'lbs8dZqwcfXChPhFPPeWvSQaAnO2', 'email': 'chelseamayah@gmail.com', 'f': 'Chelsea', 'l': 'M'},
      {'uid': '2WDlRg6gEgOIjydnVl6z1ukPjO82', 'email': 'test1@gmail.com', 'f': 'Test', 'l': 'One'},
      {'uid': 'nFSk8TOUd5YDcX9gYU5Oy6ti40u1', 'email': 'marynatasha@gmail.com', 'f': 'Mary', 'l': 'Natasha'},
      {'uid': 'RqacQlcOjShvPsW7mDgsWMXon8B2', 'email': 'johndoe77@gmail.com', 'f': 'John', 'l': 'Doe'},
      {'uid': '1LXYFu3CqXME8xOhXGpbLFFL6eG2', 'email': 'dffdnmsft@yahoo.com', 'f': 'Dffdn', 'l': 'Msft'},
    ];

    for (var user in usersToFix) {
      // Create the missing Firestore documents for each Auth user
      await _firestore.collection('users').doc(user['uid']).set({
        'uid': user['uid'],
        'email': user['email'],
        'firstName': user['f'],
        'lastName': user['l'],
        'role': _getRoleFromEmail(user['email']!),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)); // Merge ensures we don't overwrite existing data
    }
  }

}
