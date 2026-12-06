import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static Future<void>? _googleInitialization;

  // iOS must have the registered OAuth client and reversed URL scheme.
  static const _iosGoogleConfigured = bool.fromEnvironment('MONEYFLOW_IOS_GOOGLE_ENABLED');
  bool get supportsGoogle => kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      (defaultTargetPlatform == TargetPlatform.iOS && _iosGoogleConfigured);

  Stream<User?> get changes => _auth.userChanges();

  Future<void> signInWithGoogle() async {
    if (!supportsGoogle) {
      throw FirebaseAuthException(code: 'google-not-configured');
    }
    if (kIsWeb) {
      final provider = GoogleAuthProvider()
        ..setCustomParameters({'prompt': 'select_account'});
      await _auth.signInWithPopup(provider);
      return;
    }
    try {
      final google = GoogleSignIn.instance;
      await (_googleInitialization ??= google.initialize());
      final account = await google.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw FirebaseAuthException(code: 'google-not-configured');
      }
      await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: token));
    } on GoogleSignInException catch (e) {
      throw FirebaseAuthException(
        code: e.code.name == 'canceled' ? 'google-canceled' : 'google-failed',
      );
    }
  }
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }
  Future<void> register(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final user = credential.user;
    if (user != null) {
      await user.updateDisplayName(name);
      await _firestore.collection('users').doc(user.uid).set({
        'displayName': name, 'email': user.email, 'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await user.reload();
    }
  }
  Future<void> reset(String email) => _auth.sendPasswordResetEmail(email: email);
  Future<void> updateName(String name) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sesi sudah berakhir.');
    await user.updateDisplayName(name);
    await _firestore.collection('users').doc(user.uid)
        .set({'displayName': name}, SetOptions(merge: true));
    await user.reload();
  }
  Future<void> signOut() async {
    await _auth.signOut();
    if (!kIsWeb && supportsGoogle && _googleInitialization != null) {
      try {
        await _googleInitialization;
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // The Firebase session is already signed out.
      }
    }
  }
}
