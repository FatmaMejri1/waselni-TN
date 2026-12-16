import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/constants/firestore_paths.dart';
import '../domain/user_model.dart';

class AuthService {
  AuthService({FirebaseAuth? firebaseAuth, FirebaseFirestore? firestore})
    : _auth = firebaseAuth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await ensureUserProfile(credential.user);
    return credential;
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final normalizedEmail = email.trim();
    final name = displayName.trim();

    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw StateError('Firebase did not return a user after registration.');
    }

    try {
      await user.updateDisplayName(name);

      await ensureUserProfile(user, displayName: name, email: normalizedEmail);

      return credential;
    } catch (_) {
      try {
        await user.delete();
      } catch (_) {
        try {
          await _auth.signOut();
        } catch (_) {}
      }

      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Creates a passenger profile only when no profile exists for this UID.
  Future<void> ensureUserProfile(
    User? user, {
    String? displayName,
    String? email,
  }) async {
    if (user == null) {
      throw StateError('Firebase did not return a signed-in user.');
    }

    final userDoc = _firestore.collection(FirestorePaths.users).doc(user.uid);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(userDoc);
      if (snapshot.exists) {
        final data = snapshot.data();
        final existingName = data?['displayName'];
        final legacyName = data?['name'];
        final requestedName = displayName?.trim().isNotEmpty == true
            ? displayName!.trim()
            : user.displayName?.trim();

        if (requestedName?.isNotEmpty == true &&
            !(existingName is String && existingName.trim().isNotEmpty) &&
            !(legacyName is String && legacyName.trim().isNotEmpty)) {
          transaction.update(userDoc, {'displayName': requestedName});
        }
        return;
      }

      transaction.set(
        userDoc,
        UserModel(
          id: user.uid,
          displayName: displayName ?? user.displayName ?? '',
          email: email ?? user.email ?? '',
        ).toMap(),
      );
    });
  }

  /// Updates the user's display name both in Firebase Auth and in Firestore.
  Future<void> updateDisplayName(String displayName) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No user is currently signed in.');
    }

    final trimmed = displayName.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Display name cannot be empty.');
    }

    await user.updateDisplayName(trimmed);

    await _firestore.collection(FirestorePaths.users).doc(user.uid).update({
      'displayName': trimmed,
    });
  }

  Future<void> signOut() => _auth.signOut();

  /// Signs in with a Google ID token obtained by the web Google button.
  Future<UserCredential> signInWithGoogleIdToken(String idToken) async {
    final credential = GoogleAuthProvider.credential(idToken: idToken);

    return _completeGoogleSignIn(credential);
  }

  /// Signs in with Google using the native platform flow.
  /// The web platform must use the official Google sign-in button instead.
  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      throw UnsupportedError(
        'On the web, use the Google sign-in button to obtain an ID token.',
      );
    }

    final googleSignIn = GoogleSignIn.instance;

    await googleSignIn.initialize();

    final googleUser = await googleSignIn.authenticate();
    final googleAuth = googleUser.authentication;
    final idToken = googleAuth.idToken;

    if (idToken == null) {
      throw StateError('Google Sign-In did not return an ID token.');
    }

    return signInWithGoogleIdToken(idToken);
  }

  Future<UserCredential> _completeGoogleSignIn(
    OAuthCredential credential,
  ) async {
    final userCredential = await _auth.signInWithCredential(credential);

    final user = userCredential.user;

    if (user == null) {
      throw StateError('Firebase did not return a user after Google sign-in.');
    }

    await ensureUserProfile(user);

    return userCredential;
  }
}
