import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/auth_user_model.dart';
import '../models/user_model.dart';
import '../providers/api_client.dart';

class AuthRepository {
  static final AuthRepository _instance = AuthRepository._internal();
  factory AuthRepository() => _instance;
  AuthRepository._internal();

  final Dio _dio = ApiClient().dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Login user
  Future<AuthUserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/api/auth/login', data: {
        'email': email,
        'password': password,
      });

      final authUser = AuthUserModel.fromJson(response.data);
      
      // Store tokens securely
      await _storage.write(key: 'access_token', value: authUser.accessToken);
      await _storage.write(key: 'refresh_token', value: authUser.refreshToken);
      
      return authUser;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Register user
  Future<AuthUserModel> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final response = await _dio.post('/api/auth/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      });

      final authUser = AuthUserModel.fromJson(response.data);
      
      // Store tokens securely
      await _storage.write(key: 'access_token', value: authUser.accessToken);
      await _storage.write(key: 'refresh_token', value: authUser.refreshToken);
      
      return authUser;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Forgot password
  Future<void> forgotPassword({required String email}) async {
    try {
      await _dio.post('/api/auth/forgot', data: {
        'email': email,
      });
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      // Call logout endpoint if available
      await _dio.post('/api/auth/logout');
    } catch (e) {
      // Even if logout fails on server, clear local tokens
      print('Logout API call failed: $e');
    } finally {
      // Always clear local tokens
      await _storage.delete(key: 'access_token');
      await _storage.delete(key: 'refresh_token');
    }
  }

  // Get current user
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _dio.get('/api/users/me');
      // Handle the backend response structure: { success: true, data: { user data } }
      final data = response.data['data'] ?? response.data;
      return UserModel.fromJson(data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: 'access_token');
    return token != null;
  }

  // Get stored access token
  Future<String?> getAccessToken() async {
    return await _storage.read(key: 'access_token');
  }

  // Get stored refresh token
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: 'refresh_token');
  }

  // Update user profile
  Future<UserModel> updateProfile({
    required String name,
    String? avatarBase64,
  }) async {
    try {
      final response = await _dio.put('/api/users/me', data: {
        'name': name,
        if (avatarBase64 != null) 'avatarBase64': avatarBase64,
      });

      final data = response.data['data'] ?? response.data;
      return UserModel.fromJson(data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Handle Dio errors and convert to user-friendly messages
  String _handleDioError(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final data = e.response!.data;
      
      // Try to extract error message from response
      String? message;
      if (data is Map<String, dynamic>) {
        message = data['message'] ?? data['error'];
      }
      
      switch (statusCode) {
        case 400:
          return message ?? 'Invalid request. Please check your input.';
        case 401:
          return message ?? 'Invalid credentials. Please try again.';
        case 403:
          return message ?? 'Access denied. You don\'t have permission.';
        case 404:
          return message ?? 'Resource not found.';
        case 409:
          return message ?? 'Conflict. Email already exists.';
        case 422:
          return message ?? 'Validation error. Please check your input.';
        case 500:
          return message ?? 'Server error. Please try again later.';
        default:
          return message ?? 'An unexpected error occurred.';
      }
    } else if (e.type == DioExceptionType.connectionTimeout ||
               e.type == DioExceptionType.receiveTimeout) {
      return 'Connection timeout. Please check your internet connection.';
    } else if (e.type == DioExceptionType.connectionError) {
      return 'No internet connection. Please check your network.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
}
