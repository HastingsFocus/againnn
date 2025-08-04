import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  /// Add user to Firestore if not exists
  Future<void> _addUserToFirestore(User user) async {
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      await _firestore.collection('users').doc(user.uid).set({
        'email': user.email ?? '',
        'displayName': user.displayName ?? 'Anonymous',
        'createdAt': FieldValue.serverTimestamp(),
        'lastSeen': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Email sign up + add to Firestore
  Future<User?> signUp(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await _addUserToFirestore(cred.user!);
      return cred.user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Failed to sign up';
    }
  }

  /// Sign in with Google
  Future<User?> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null; // user cancelled

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final cred = await _auth.signInWithCredential(credential);
      await _addUserToFirestore(cred.user!);
      return cred.user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Google sign-in failed';
    } catch (e) {
      throw 'Google sign-in failed: $e';
    }
  }

  /// Sign in with Facebook
  Future<User?> signInWithFacebook() async {
    try {
      final result = await FacebookAuth.instance.login();
      if (result.status == LoginStatus.success) {
        final credential = FacebookAuthProvider.credential(result.accessToken!.token);
        final cred = await _auth.signInWithCredential(credential);
        await _addUserToFirestore(cred.user!);
        return cred.user;
      } else {
        throw result.message ?? 'Facebook sign-in failed';
      }
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Facebook sign-in failed';
    } catch (e) {
      throw 'Facebook sign-in failed: $e';
    }
  }

  /// Sign in with email & password
  Future<User?> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return cred.user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Failed to sign in';
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Failed to send password reset email';
    }
  }

  /// Check if user has set up profile
  Future<bool> isProfileSetup(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return false;

    final displayName = doc['displayName'];
    return displayName != null && displayName != '' && displayName != 'Anonymous';
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Current user
  User? get currentUser => _auth.currentUser;
}
