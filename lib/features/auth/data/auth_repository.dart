import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> get changes => _auth.userChanges();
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
  Future<void> signOut() => _auth.signOut();
}
