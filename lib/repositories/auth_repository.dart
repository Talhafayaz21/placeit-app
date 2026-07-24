import '../models/auth_user.dart';
import '../core/services/auth_service.dart';

class AuthRepository {
  AuthRepository({AuthService? service})
      : _service = service ?? AuthService();

  final AuthService _service;

  Future<AuthUser> login(
    String email,
    String password,
  ) {
    return _service.login(
      email: email,
      password: password,
    );
  }

  Future<AuthUser> signup(
    String fullName,
    String email,
    String password,
  ) {
    return _service.signup(
      fullName: fullName,
      email: email,
      password: password,
    );
  }

  Future<void> logout() {
    return _service.logout();
  }
} 