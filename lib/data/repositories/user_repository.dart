import 'package:dio/dio.dart';
import '../models/paginated_response_model.dart';
import '../models/user_model.dart';
import '../models/role_enum.dart';
import '../providers/api_client.dart';

class UserRepository {
  static final UserRepository _instance = UserRepository._internal();
  factory UserRepository() => _instance;
  UserRepository._internal();

  final Dio _dio = ApiClient().dio;

  // Get users with pagination
  Future<PaginatedUsersResponse> getUsers({
    int page = 1,
    int limit = 8,
    String? search,
    String? role,
    String? sortBy = 'createdAt',
    String? sortOrder = 'desc',
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (search != null && search.isNotEmpty) {
        queryParameters['q'] = search;
      }

      if (role != null && role.isNotEmpty && role != 'all') {
        queryParameters['role'] = role;
      }

      if (sortBy != null && sortBy.isNotEmpty) {
        queryParameters['sortBy'] = sortBy;
      }

      if (sortOrder != null && sortOrder.isNotEmpty) {
        queryParameters['sortOrder'] = sortOrder;
      }

      final response = await _dio.get(
        '/api/users',
        queryParameters: queryParameters,
      );

      return PaginatedUsersResponse.fromJson(
        response.data,
        (json) => UserModel.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Get user by ID
  Future<UserModel> getUserById(String userId) async {
    try {
      final response = await _dio.get('/api/users/$userId');
      final data = response.data['data'] ?? response.data;
      return UserModel.fromJson(data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Create new user (admin only)
  Future<UserModel> createUser({
    required String name,
    required String email,
    required String password,
    required Role role,
  }) async {
    try {
      final response = await _dio.post(
        '/api/users',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'role': role.name,
        },
      );
      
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
          return message ?? 'Authentication required.';
        case 403:
          return message ?? 'Access denied. You don\'t have permission.';
        case 404:
          return message ?? 'User not found.';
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
