import 'package:dio/dio.dart';

import '../../models/auth_user.dart';
import 'api_service.dart';

class AuthService {
  AuthService({ApiService? api})
      : _api = api ?? ApiService();

  final ApiService _api;

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _api.post(
        "/auth/login",
        body: {
          "email": email,
          "password": password,
        },
      );

      final data = response.data;

      _api.setToken(data["access_token"]);

      /// Fetch user profile
      final me = await _api.get("/users/me");

      final user = me.data;

      return AuthUser(
        id: user["id"].toString(),
        email: user["email"],
        fullName: user["full_name"],
      );
    } on DioException catch (e) {
      throw AuthException(
        e.response?.data.toString() ??
            e.message ??
            "Login failed",
      );
    }
  }

  Future<AuthUser> signup({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _api.post(
        "/auth/register",
        body: {
          "full_name": fullName,
          "email": email,
          "password": password,
        },
      );

      final data = response.data;

      _api.setToken(data["access_token"]);

      /// Fetch profile after signup
      final me = await _api.get("/users/me");

      final user = me.data;

      return AuthUser(
        id: user["id"].toString(),
        email: user["email"],
        fullName: user["full_name"],
      );
    } on DioException catch (e) {
      throw AuthException(
        e.response?.data.toString() ??
            e.message ??
            "Signup failed",
      );
    }
  }

  Future<void> logout() async {
    _api.clearToken();
  }
}

class AuthException implements Exception {
  final String message;

  AuthException(this.message);

  @override
  String toString() => message;
}