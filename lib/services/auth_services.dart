import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn();
  static final FacebookAuth _facebookAuth = FacebookAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;

  // Email/password sign-in
  static Future<UserCredential> signInWithEmail(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _ensureUserDocument(credential.user);
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Email/password registration
  static Future<UserCredential> registerWithEmail(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _ensureUserDocument(credential.user);
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Google Sign-In
  static Future<UserCredential?> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // User cancelled the sign-in
        return null;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      await _ensureUserDocument(userCredential.user);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Google sign-in failed: $e');
    }
  }

  // Facebook Sign-In
  static Future<UserCredential?> signInWithFacebook() async {
    try {
      final LoginResult result = await _facebookAuth.login();
      if (result.status == LoginStatus.success) {
        final AccessToken accessToken = result.accessToken!;
        final credential = FacebookAuthProvider.credential(accessToken.token);
        final userCredential = await _auth.signInWithCredential(credential);
        await _ensureUserDocument(userCredential.user);
        return userCredential;
      } else if (result.status == LoginStatus.cancelled) {
        return null;
      } else {
        throw Exception('Facebook login error: ${result.message}');
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Facebook sign-in failed: $e');
    }
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      // Always sign out from Firebase Auth (main logout)
      await _auth.signOut();

      // Try to sign out from Google (non-critical, ignore errors)
      try {
        await _googleSignIn.signOut();
      } catch (e) {
        print('Google sign out warning: $e');
        // Continue even if Google logout fails
      }

      // Try to sign out from Facebook (non-critical, ignore errors)
      try {
        await _facebookAuth.logOut();
      } catch (e) {
        print('Facebook sign out warning: $e');
        // Continue even if Facebook logout fails
      }
    } catch (e) {
      throw Exception('Firebase sign out failed: $e');
    }
  }

  // Send password reset email
  static Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Update user profile (Updated to modern Firebase Auth methods)
  static Future<void> updateUserProfile({
    String? displayName,
    String? photoURL,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('No user logged in');
      }

      // Update name if provided
      if (displayName != null) {
        await user.updateDisplayName(displayName);
      }

      // Update photo if provided
      if (photoURL != null) {
        await user.updatePhotoURL(photoURL);
      }

      // Refresh token to reflect changes
      await user.reload();

      await _ensureUserDocument(_auth.currentUser);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Delete user account
  static Future<void> deleteUserAccount() async {
    try {
      await _auth.currentUser?.delete();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Email verification
  static Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Helper function to handle Firebase Auth exceptions
  static FirebaseAuthException _handleAuthException(FirebaseAuthException e) {
    // Pwede mong i-customize ito sa future para magbalik ng specific error messages
    return e;
  }

  // Check if user is logged in
  static bool isUserLoggedIn() {
    return _auth.currentUser != null;
  }

  // Get current user email
  static String? getCurrentUserEmail() {
    return _auth.currentUser?.email;
  }

  // Get current user UID
  static String? getCurrentUserUID() {
    return _auth.currentUser?.uid;
  }

  // Get user profile from Firestore
  static Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      throw Exception('Failed to fetch user profile: $e');
    }
  }

  // Update user profile in Firestore
  static Future<void> updateUserProfileInFirestore({
    required String uid,
    String? fullName,
    String? phoneNumber,
    String? accountType,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final data = <String, dynamic>{
        if (fullName != null) 'full_name': fullName,
        if (phoneNumber != null) 'phone_number': phoneNumber,
        if (accountType != null) 'account_type': accountType,
        if (additionalData != null) ...additionalData,
        'updated_at': FieldValue.serverTimestamp(),
      };

      await _db.collection('users').doc(uid).update(data);
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }

  static Future<void> _ensureUserDocument(User? user) async {
    if (user == null) return;

    final ref = _db.collection('users').doc(user.uid);
    final snapshot = await ref.get();

    final baseData = <String, dynamic>{
      'email': user.email,
      'displayName': user.displayName,
      'photoURL': user.photoURL,
      'lastLoginAt': FieldValue.serverTimestamp(),
    };

    if (!snapshot.exists) {
      await ref.set({
        ...baseData,
        'createdAt': FieldValue.serverTimestamp(),
        'uid': user.uid,
      });
    } else {
      await ref.set(baseData, SetOptions(merge: true));
    }
  }
}
