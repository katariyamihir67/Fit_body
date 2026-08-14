import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  // Signup
  Future<String?> signUp(String name, String email, String password) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'name': name,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'weight': 70.0, // Default values
        'height': 170,
        'age': 25,
        'goal': 'General Fitness',
      });
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'invalid-email':
          return 'The email address is not valid.';
        case 'operation-not-allowed':
          return 'Email/password accounts are not enabled.';
        case 'weak-password':
          return 'The password is too weak.';
        default:
          return e.message ?? 'An unknown error occurred during signup.';
      }
    } catch (e) {
      return 'Unexpected error: ${e.toString()}';
    }
  }

  // Login
  Future<String?> logIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'No user found with this email.';
        case 'wrong-password':
          return 'Incorrect password.';
        case 'user-disabled':
          return 'This user has been disabled.';
        case 'invalid-credential':
          return 'Invalid login credentials.';
        default:
          return e.message ?? 'An unknown error occurred during login.';
      }
    } catch (e) {
      return 'Unexpected error: ${e.toString()}';
    }
  }

  // Reset or Change Password
  Future<String?> resetPassword(String email, [String? newPassword]) async {
    try {
      if (newPassword != null) {
        final user = _auth.currentUser;
        if (user != null && user.email == email) {
          await user.updatePassword(newPassword);
          return null;
        } else {
          return "User session expired or email mismatch.";
        }
      } else {
        await _auth.sendPasswordResetEmail(email: email);
        return null;
      }
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // Get current logged in user name
  Future<String?> getCurrentUserName() async {
    final profile = await getUserProfile();
    return profile?['name'];
  }

  // Get current logged in user email
  Future<String?> getCurrentUserEmail() async {
    return _auth.currentUser?.email;
  }

  // Get full user profile
  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      return doc.data();
    } catch (e) {
      debugPrint("Error fetching profile: $e");
      return null;
    }
  }

  // Update user profile
  Future<void> updateUserProfile(Map<String, dynamic> newProfileData) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      await _firestore.collection('users').doc(user.uid).set(newProfileData, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error updating profile: $e");
    }
  }

  // Check if logged in
  Future<bool> isLoggedIn() async {
    try {
      return _auth.currentUser != null;
    } catch (e) {
      return false;
    }
  }

  // Logout
  Future<void> logOut() async {
    await _auth.signOut();
  }
}
