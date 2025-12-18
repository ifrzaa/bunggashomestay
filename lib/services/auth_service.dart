import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Hardcoded host accounts
  final List<String> _hostEmails = [
    "host@bunggas.com",
    // Add more host emails here if needed
  ];

  // Helper to check if email belongs to a host
  bool _isHost(String email) {
    return _hostEmails.contains(email.trim().toLowerCase());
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
  // 1. SIGN IN (Modified to return Role for UI Navigation)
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
      bool isHost = _isHost(email);

      return {
        'success': true,
        'user': userCredential.user,
        'role': isHost ? 'host' : 'user', // UI uses this to redirect
        'message': 'Login successful'
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': _getErrorMessage(e.code),
      };
    } catch (e, stack) {
      print("LOGIN ERROR: $e");
      print("STACKTRACE: $stack");
      return {
        'success': false,
        'message': 'An unexpected error occurred',
      };
    }
  }

  // =========================================================
  // 2. REGISTER (Modified to SAVE Role to Database)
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
      // Create user in Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = userCredential.user!.uid;
      final avatarStyle = "personas";
      final avatarSeed = uid;
      final photoUrl = diceBearUrl(style: avatarStyle, seed: avatarSeed);

      // Determine Role
      String role = _isHost(email) ? 'host' : 'user';

      // Create user document
      UserModel newUser = UserModel(
        uid: uid,
        email: email.trim(),
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        dateOfBirth: dateOfBirth,
        createdAt: DateTime.now(),
        avatarStyle: avatarStyle,
        avatarSeed: avatarSeed,
        photoUrl: photoUrl,
      );

      // Save 'role' to Firestore along with user data
      // We combine newUser.toMap() with our custom 'role' field
      Map<String, dynamic> userData = newUser.toMap();
      userData['role'] = role;

      await _firestore.collection('users').doc(uid).set(userData);

      return {
        'success': true,
        'user': userCredential.user,
        'role': role,
        'message': 'Registration successful'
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
  // 3. GOOGLE SIGN IN (Modified to SAVE Role)
  // =========================================================
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        return {
          'success': false,
          'message': 'Google sign in was cancelled',
        };
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(credential);
      final uid = userCredential.user!.uid;
      final email = userCredential.user!.email ?? '';

      // Check if user document exists
      final userDoc = await _firestore.collection('users').doc(uid).get();

      String role = 'user'; // Default

      if (!userDoc.exists) {
        // New Google User
        final avatarStyle = "personas";
        final avatarSeed = uid;
        final photoUrl = diceBearUrl(style: avatarStyle, seed: avatarSeed);

        // Determine Role
        role = _isHost(email) ? 'host' : 'user';

        UserModel newUser = UserModel(
          uid: uid,
          email: email,
          firstName: userCredential.user!.displayName?.split(' ').first ?? '',
          lastName: userCredential.user!.displayName?.split(' ').last ?? '',
          phoneNumber: userCredential.user!.phoneNumber ?? '',
          dateOfBirth: DateTime.now(),
          createdAt: DateTime.now(),
          avatarStyle: avatarStyle,
          avatarSeed: avatarSeed,
          photoUrl: photoUrl,
        );

        // Save 'role' to Firestore
        Map<String, dynamic> userData = newUser.toMap();
        userData['role'] = role;

        await _firestore.collection('users').doc(uid).set(userData);
      } else {
        // Existing user: Fetch their role
        role = userDoc.data()?['role'] ?? 'user';
      }

      return {
        'success': true,
        'user': userCredential.user,
        'role': role,
        'message': 'Google sign in successful'
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to sign in with Google',
      };
    }
  }

  // =========================================================
  // 4. HELPER: GET CURRENT USER ROLE (New)
  // =========================================================
  // Call this when the app starts to decide which screen to show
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
      return {
        'success': true,
        'message': 'Password reset email sent',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'message': _getErrorMessage(e.code),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to send password reset email',
      };
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // Get user data from Firestore
  Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      return null;
    }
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
}
