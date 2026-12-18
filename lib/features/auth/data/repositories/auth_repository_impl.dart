import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource dataSource;
  AuthRepositoryImpl(this.dataSource);

  @override
  Stream<UserEntity?> authStateChanges() => dataSource.authStateChanges();

  @override
  Future<UserEntity> login(String email, String password) async {
    try {
      return await dataSource.login(email, password);
    } on FirebaseAuthException catch (error) {
      throw Failure(_authMessage(error));
    }
  }

  @override
  Future<UserEntity> register(
    String fullName,
    String email,
    String password,
  ) async {
    try {
      return await dataSource.register(fullName, email, password);
    } on FirebaseAuthException catch (error) {
      throw Failure(_authMessage(error));
    }
  }

  @override
  Future<void> logout() => dataSource.logout();

  @override
  Future<void> resetPassword(String email) async {
    try {
      await dataSource.resetPassword(email);
    } on FirebaseAuthException catch (error) {
      throw Failure(_authMessage(error));
    }
  }

  String _authMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'invalid-credential':
      case 'wrong-password':
        return 'Email or password is incorrect.';
      case 'user-not-found':
        return 'No account exists for this email.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'weak-password':
        return 'Choose a stronger password.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'Check your internet connection and try again.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
