import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models.dart';
import 'firestore_service.dart';

// Handles logging in and out, and creating staff accounts.
// Based on the Firebase teammate's AuthService.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Logs in and returns the person's profile: {'name': ..., 'role': ...}
  Future<Map<String, String>> login({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // The staff profile is in the 'Users' collection.
      // Its document id is the same as the Firebase user id (uid).
      DocumentSnapshot<Map<String, dynamic>> doc =
          await _firestore.collection('Users').doc(cred.user!.uid).get();

      // No profile: not allowed in
      if (!doc.exists) {
        await _auth.signOut();
        throw Exception(
          'No staff profile found for this account. Ask the administrator.',
        );
      }

      Map<String, dynamic> data = doc.data()!;

      // Switched off by the administrator: not allowed in
      if (data['active'] == false) {
        await _auth.signOut();
        throw Exception(
          'Your account has been deactivated. Contact the administrator.',
        );
      }

      await FirestoreService().addLog('Logged in');

      return {
        'name': (data['username'] ?? email).toString(),
        'role': cleanRole((data['role'] ?? '').toString()),
      };
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e.code));
    }
  }

  // Sign the current user out
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Send a password reset email
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e.code));
    }
  }

  // Used by the administrator to create a staff account.
  // Normally, creating an account signs you in as that new person.
  // To keep the administrator signed in, we create the account through a
  // second, separate connection to Firebase (called 'helper').
  Future<void> createStaffAccount({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      FirebaseApp helperApp;
      try {
        helperApp = Firebase.app('helper'); // already exists
      } catch (e) {
        helperApp = await Firebase.initializeApp(
          name: 'helper',
          options: Firebase.app().options,
        );
      }

      FirebaseAuth helperAuth = FirebaseAuth.instanceFor(app: helperApp);
      UserCredential cred = await helperAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      String uid = cred.user!.uid;
      await helperAuth.signOut();

      // Save the staff profile (this uses the administrator's own login)
      await _firestore.collection('Users').doc(uid).set({
        'userId': uid,
        'username': name.trim(),
        'email': email.trim(),
        'role': role,
        'active': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e.code));
    }
  }

  // Turns Firebase error codes into messages a person can read
  String _mapAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Authentication error: $code';
    }
  }
}