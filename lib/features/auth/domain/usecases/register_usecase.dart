import '../repositories/auth_repository.dart';
import '../entities/user_entity.dart';

class RegisterUseCase {
  final AuthRepository repository;
  const RegisterUseCase(this.repository);

  Future<UserEntity> call(String fullName, String email, String password) {
    return repository.register(fullName.trim(), email.trim(), password);
  }
}
