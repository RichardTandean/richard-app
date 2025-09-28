import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../app/env/env.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  late Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  void initialize() {
    _dio = Dio(BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: Duration(milliseconds: Env.apiTimeout),
      receiveTimeout: Duration(milliseconds: Env.apiTimeout),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) {
        return status != null && status < 500;
      },
    ));

    _dio.interceptors.addAll([
      _AuthInterceptor(_storage),
      _LoggingInterceptor(),
    ]);
  }

  Dio get dio => _dio;
}

class _AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;

  _AuthInterceptor(this._storage);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.read(key: 'access_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Token expired, try to refresh
      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken != null) {
        try {
          final newTokens = await _refreshToken(refreshToken);
          if (newTokens != null) {
            await _storage.write(key: 'access_token', value: newTokens['access_token']);
            await _storage.write(key: 'refresh_token', value: newTokens['refresh_token']);
            
            // Retry the original request
            final options = err.requestOptions;
            options.headers['Authorization'] = 'Bearer ${newTokens['access_token']}';
            final response = await ApiClient()._dio.fetch(options);
            handler.resolve(response);
            return;
          }
        } catch (e) {
          // Refresh failed, clear tokens
          await _storage.delete(key: 'access_token');
          await _storage.delete(key: 'refresh_token');
        }
      }
    }
    handler.next(err);
  }

  Future<Map<String, dynamic>?> _refreshToken(String refreshToken) async {
    try {
      final response = await ApiClient()._dio.post(
        '/api/auth/refresh',
        data: {'refresh_token': refreshToken},
      );
      return response.data;
    } catch (e) {
      return null;
    }
  }
}

class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print('🚀 REQUEST[${options.method}] => PATH: ${options.path}');
    print('Headers: ${options.headers}');
    if (options.data != null) {
      print('Data: ${options.data}');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print('✅ RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
    print('Data: ${response.data}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print('❌ ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}');
    print('Error: ${err.message}');
    print('Error Type: ${err.type}');
    print('Error Code: ${err.error}');
    
    // Enhanced debugging for network issues
    if (err.type == DioExceptionType.connectionError) {
      print('🔍 CONNECTION ERROR DETAILS:');
      print('  - Base URL: ${err.requestOptions.baseUrl}');
      print('  - Full URL: ${err.requestOptions.uri}');
      print('  - Connection timeout: ${err.requestOptions.connectTimeout}');
      print('  - Receive timeout: ${err.requestOptions.receiveTimeout}');
      print('  - Error: ${err.error}');
    }
    
    if (err.type == DioExceptionType.unknown) {
      print('🔍 UNKNOWN ERROR DETAILS:');
      print('  - Error: ${err.error}');
      print('  - Message: ${err.message}');
      print('  - Type: ${err.type}');
    }
    
    if (err.type == DioExceptionType.connectionTimeout) {
      print('🔍 CONNECTION TIMEOUT:');
      print('  - URL: ${err.requestOptions.uri}');
      print('  - Timeout: ${err.requestOptions.connectTimeout}');
    }
    
    if (err.type == DioExceptionType.receiveTimeout) {
      print('🔍 RECEIVE TIMEOUT:');
      print('  - URL: ${err.requestOptions.uri}');
      print('  - Timeout: ${err.requestOptions.receiveTimeout}');
    }
    
    handler.next(err);
  }
}
