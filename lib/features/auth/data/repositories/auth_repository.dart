import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/login_response.dart';
import '../models/user_model.dart';

/// Authentication repository
class AuthRepository {
  final DioClient _dioClient;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  AuthRepository(this._dioClient);

  /// Login with email and password
  Future<LoginResponse> login(String email, String password) async {
    try {
      final response = await _dioClient.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      final loginResponse = LoginResponse.fromJson(response.data);

      // Store tokens
      await _storage.write(
        key: AppConstants.authTokenKey,
        value: loginResponse.accessToken,
      );
      await _storage.write(
        key: AppConstants.refreshTokenKey,
        value: loginResponse.refreshToken,
      );

      return loginResponse;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Identifiants invalides');
      }
      throw Exception('Erreur de connexion: ${e.message}');
    } catch (e) {
      throw Exception('Erreur inattendue: $e');
    }
  }

  /// Register new user
  Future<LoginResponse> register(
    String email,
    String password,
    String nom,
  ) async {
    try {
      final response = await _dioClient.post(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          'nom': nom,
        },
      );

      final loginResponse = LoginResponse.fromJson(response.data);

      // Store tokens
      await _storage.write(
        key: AppConstants.authTokenKey,
        value: loginResponse.accessToken,
      );
      await _storage.write(
        key: AppConstants.refreshTokenKey,
        value: loginResponse.refreshToken,
      );

      return loginResponse;
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw Exception('Email déjà utilisé');
      }
      throw Exception('Erreur d\'inscription: ${e.message}');
    } catch (e) {
      throw Exception('Erreur inattendue: $e');
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      // Call logout endpoint (optional)
      await _dioClient.post('/auth/logout');
    } catch (e) {
      // Continue even if API call fails
    } finally {
      // Always clear local storage
      await _storage.delete(key: AppConstants.authTokenKey);
      await _storage.delete(key: AppConstants.refreshTokenKey);
    }
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await _storage.read(key: AppConstants.authTokenKey);
    return token != null;
  }

  /// Get current user info
  Future<UserModel?> getCurrentUser() async {
    try {
      final response = await _dioClient.get('/auth/me');
      return UserModel.fromJson(response.data['user']);
    } catch (e) {
      return null;
    }
  }

  /// Get stored token
  Future<String?> getToken() async {
    return await _storage.read(key: AppConstants.authTokenKey);
  }

  /// Refresh access token
  Future<String> refreshToken() async {
    try {
      final refreshToken = await _storage.read(key: AppConstants.refreshTokenKey);
      if (refreshToken == null) {
        throw Exception('No refresh token');
      }

      final response = await _dioClient.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final newAccessToken = response.data['accessToken'];
      await _storage.write(
        key: AppConstants.authTokenKey,
        value: newAccessToken,
      );

      return newAccessToken;
    } catch (e) {
      // If refresh fails, logout user
      await logout();
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }
  }
}
