import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<UserModel?> authStateChanges() {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      final document = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();
      if (!document.exists) {
        return UserModel(
          uid: firebaseUser.uid,
          fullName: firebaseUser.displayName ?? '',
          email: firebaseUser.email ?? '',
        );
      }
      return UserModel.fromMap(document.data()!);
    });
  }

  Future<UserModel> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    final document = await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .get();
    if (document.exists) return UserModel.fromMap(document.data()!);
    return UserModel(
      uid: firebaseUser.uid,
      fullName: '',
      email: firebaseUser.email ?? email,
    );
  }

  Future<UserModel> register(
    String fullName,
    String email,
    String password,
  ) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final firebaseUser = credential.user;
    if (firebaseUser == null) throw FirebaseAuthException(code: 'unknown');
    await firebaseUser.updateDisplayName(fullName.trim());
    final user = UserModel(
      uid: firebaseUser.uid,
      fullName: fullName.trim(),
      email: email.trim(),
    );
    await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .set(user.toMap());
    return user;
  }

  Future<void> logout() => _auth.signOut();
  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);
}
