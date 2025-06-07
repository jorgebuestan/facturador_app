import 'dart:convert';
import 'package:facturador_app/app/constant/config.dart';
import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/models/auth_response.dart';
import 'package:facturador_app/controller/models/user_response.dart';
import 'package:facturador_app/core/errors/exceptions.dart';
import 'package:facturador_app/core/errors/failures.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';

class AuthRepository {
  final ApiClient apiClient;
  final FlutterSecureStorage secureStorage;

  AuthRepository({required this.apiClient, required this.secureStorage});

  /// Login with email and password
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final loginResponse = await apiClient.post(
        endpoint: ApiConstants.loginEndpoint,
        data: {'email': email.trim(), 'password': password},
        isAuthRequired: false,
      );

      final token = loginResponse['token'];

      await secureStorage.write(key: ApiConstants.authTokenKey, value: token);

      final userResponse = await apiClient.post(
        endpoint: ApiConstants.userProfileEndpoint,
      );

      final userData = UserResponse.fromJson(userResponse['user']);

      final authResponse = AuthResponse.fromJson({
        ...loginResponse,
        'user': userData.toJson(),
      });

      await secureStorage.write(
        key: ApiConstants.userDataKey,
        value: json.encode(authResponse.toJson()),
      );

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
    await _clearAuthData();
    // try {
    //   // Call logout endpoint if token exists
    //   final token = await secureStorage.read(key: ApiConstants.authTokenKey);
    //   if (token != null) {
    //     try {
    //       await apiClient.post(endpoint:  ApiConstants.logoutEndpoint);
    //     } catch (e) {
    //       // If logout fails on server side, continue with local logout
    //       print('Server logout failed: $e');
    //     }
    //   }
    // } finally {
    //   // Always clear local data
    //   await _clearAuthData();
    // }
  }

  /// Check if user is currently authenticated
  Future<bool> isAuthenticated() async {
    try {
      final token = await secureStorage.read(key: ApiConstants.authTokenKey);

      Logger().i('Auth token: $token');
      if (token == null) return false;

      // Check if token is expired
      final userData = await secureStorage.read(key: ApiConstants.userDataKey);
      if (userData == null) return false;

      // Validate token with server
      try {
        final response = await apiClient.post(
          endpoint: ApiConstants.userProfileEndpoint,
        );

        Logger().i('Token validation response: $response');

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
  Future<AuthResponse?> getCurrentUser() async {
    try {
      final userData = await secureStorage.read(key: ApiConstants.userDataKey);
      if (userData == null) return null;

      final userMap = json.decode(userData) as Map<String, dynamic>;
      return AuthResponse.fromJson(userMap);
    } catch (e) {
      return null;
    }
  }

  /// Refresh access token
  Future<AuthResponse> refreshToken() async {
    try {
      final refreshToken = await secureStorage.read(
        key: ApiConstants.refreshTokenKey,
      );
      if (refreshToken == null) {
        throw const AuthenticationException(
          message: 'No refresh token available',
        );
      }

      final response = await apiClient.post(
        endpoint: ApiConstants.refreshTokenEndpoint,
        data: {'refresh_token': refreshToken},
      );

      final authResponse = AuthResponse.fromJson(response);

      // Store new tokens
      // await _storeAuthData(authResponse);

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

  /// Clear all stored authentication data
  Future<void> _clearAuthData() async {
    await Future.wait([
      secureStorage.delete(key: ApiConstants.authTokenKey),
      secureStorage.delete(key: ApiConstants.refreshTokenKey),
      secureStorage.delete(key: ApiConstants.userDataKey),
    ]);
  }
}
