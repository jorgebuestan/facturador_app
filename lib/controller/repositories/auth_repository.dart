import 'dart:convert';
import 'package:facturador_app/app/constant/config.dart';
import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/models/auth_response.dart';
import 'package:facturador_app/controller/models/user_response.dart';
import 'package:facturador_app/core/errors/exceptions.dart';
import 'package:facturador_app/core/errors/failures.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepository {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  AuthRepository({required this.apiClient, required this.sharedPreferences});

  /// Login with email and password
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await apiClient.post(
        ApiConstants.loginEndpoint,
        data: {'email': email.trim().toLowerCase(), 'password': password},
      );

      final authResponse = AuthResponse.fromJson(response);

      // Store tokens and user data
      await _storeAuthData(authResponse);

      return authResponse;
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      throw ServerFailure(
        message: 'Error inesperado durante el login: ${e.toString()}',
      );
    }
  }

  /// Logout user and clear stored data
  Future<void> logout() async {
    try {
      // Call logout endpoint if token exists
      final token = sharedPreferences.getString(ApiConstants.accessTokenKey);
      if (token != null) {
        try {
          await apiClient.post(ApiConstants.logoutEndpoint);
        } catch (e) {
          // If logout fails on server side, continue with local logout
          print('Server logout failed: $e');
        }
      }
    } finally {
      // Always clear local data
      await _clearAuthData();
    }
  }

  /// Check if user is currently authenticated
  Future<bool> isAuthenticated() async {
    try {
      final token = sharedPreferences.getString(ApiConstants.accessTokenKey);
      if (token == null) return false;

      // Check if token is expired
      final userData = sharedPreferences.getString(ApiConstants.userDataKey);
      if (userData == null) return false;

      // Validate token with server
      try {
        await apiClient.get(ApiConstants.userProfileEndpoint);
        return true;
      } on AuthenticationException {
        // Token is invalid, clear data
        await _clearAuthData();
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Get current user data
  Future<UserResponse?> getCurrentUser() async {
    try {
      final userData = sharedPreferences.getString(ApiConstants.userDataKey);
      if (userData == null) return null;

      final userMap = json.decode(userData) as Map<String, dynamic>;
      return UserResponse.fromJson(userMap);
    } catch (e) {
      return null;
    }
  }

  /// Refresh access token
  Future<AuthResponse> refreshToken() async {
    try {
      final refreshToken = sharedPreferences.getString(
        ApiConstants.refreshTokenKey,
      );
      if (refreshToken == null) {
        throw const AuthenticationException(
          message: 'No refresh token available',
        );
      }

      final response = await apiClient.post(
        ApiConstants.refreshTokenEndpoint,
        data: {'refresh_token': refreshToken},
      );

      final authResponse = AuthResponse.fromJson(response);

      // Store new tokens
      await _storeAuthData(authResponse);

      return authResponse;
    } on ServerException catch (e) {
      await _clearAuthData();
      throw AuthenticationFailure(message: e.message);
    } on NetworkException catch (e) {
      throw NetworkFailure(message: e.message);
    } on AuthenticationException catch (e) {
      await _clearAuthData();
      throw AuthenticationFailure(message: e.message);
    } catch (e) {
      await _clearAuthData();
      throw AuthenticationFailure(
        message: 'Error al refrescar el token: ${e.toString()}',
      );
    }
  }

  /// Store authentication data locally
  Future<void> _storeAuthData(AuthResponse authResponse) async {
    await Future.wait([
      sharedPreferences.setString(
        ApiConstants.accessTokenKey,
        authResponse.token,
      ),
      sharedPreferences.setString(
        ApiConstants.refreshTokenKey,
        authResponse.token,
      ),
    ]);
  }

  /// Clear all stored authentication data
  Future<void> _clearAuthData() async {
    await Future.wait([
      sharedPreferences.remove(ApiConstants.accessTokenKey),
      sharedPreferences.remove(ApiConstants.refreshTokenKey),
      sharedPreferences.remove(ApiConstants.userDataKey),
    ]);
  }
}
