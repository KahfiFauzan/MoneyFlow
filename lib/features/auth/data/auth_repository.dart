import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../domain/auth_actions.dart';

class AuthRepository implements AuthActions {
  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static Future<void>? _googleInitialization;

  // iOS must have the registered OAuth client and reversed URL scheme.
  static const _iosGoogleConfigured = bool.fromEnvironment('MONEYFLOW_IOS_GOOGLE_ENABLED', defaultValue: true);
  @override
  bool get supportsGoogle => kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      (defaultTargetPlatform == TargetPlatform.iOS && _iosGoogleConfigured);

  Stream<User?> get changes => _auth.userChanges();

  @override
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
      const webClient = String.fromEnvironment('MONEYFLOW_GOOGLE_WEB_CLIENT_ID');
      try {
        await (_googleInitialization ??= google.initialize(
          serverClientId: webClient.isEmpty ? null : webClient,
        ));
      } catch (_) {
        _googleInitialization = null;
        rethrow;
      }
      final account = await google.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw FirebaseAuthException(code: 'google-not-configured');
      }
      await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: token));
    } on GoogleSignInException catch (e) {
      throw FirebaseAuthException(
        code: switch (e.code.name) {
          'canceled' => 'google-canceled',
          'clientConfigurationError' || 'providerConfigurationError' => 'google-not-configured',
          'interrupted' => 'google-interrupted',
          'uiUnavailable' => 'google-ui-unavailable',
          _ => 'google-failed',
        },
      );
    }
  }
  @override
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }
  @override
  Future<void> register(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final user = credential.user;
    if (user == null) throw FirebaseAuthException(code: 'invalid-credential');
    // Auth identity already exists. A metadata failure must not falsely
    // report account creation as failed or prompt duplicate registration.
    try {
      await user.updateDisplayName(name);
      await user.reload();
    } catch (e) {
      debugPrint('MoneyFlow profile initialization: ${e.runtimeType}');
    }
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'displayName': name, 'email': user.email, 'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)).timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('MoneyFlow profile metadata initialization: ${e.runtimeType}');
    }
  }
  @override
  Future<void> reset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Same public result for known and unknown addresses.
      if (e.code != 'user-not-found') rethrow;
    }
  }
  Future<void> updateName(String name, {String? expectedUid}) async {
    final value = name.trim();
    if (value.length < 2 || value.length > 40) {
      throw ArgumentError('Nama harus 2–40 karakter.');
    }
    final user = _auth.currentUser;
    if (user == null || (expectedUid != null && user.uid != expectedUid)) {
      throw StateError('Sesi sudah berakhir.');
    }
    // Firebase Auth is the authoritative display name. Its userChanges stream
    // updates the dashboard, wallet label and assistant without a restart.
    await user.updateDisplayName(value);
    try {
      await _firestore.collection('users').doc(user.uid)
        .set({'displayName': value}, SetOptions(merge: true))
        .timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('MoneyFlow profile metadata: ${e.runtimeType}');
    }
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
