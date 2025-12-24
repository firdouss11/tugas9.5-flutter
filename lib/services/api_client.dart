import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/auth_response.dart';
import '../models/user.dart';
import '../models/api_response.dart';
import '../models/users_pagination_response.dart';

class ApiClient {
  static const String baseUrl = 'http://localhost:8000/api';
  static const Duration timeoutDuration = Duration(seconds: 30);

  final http.Client _httpClient;
  String? _token;

  ApiClient({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  void setToken(String token) {
    _token = token;
  }

  void clearToken() {
    _token = null;
  }

  Map<String, String> _getHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  Future<T> _makeRequest<T>(
    String method,
    String endpoint,
    T Function(dynamic) fromJson, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
    bool includeAuth = true,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint').replace(
        queryParameters: queryParameters,
      );

      late http.Response response;

      final headers = _getHeaders(includeAuth: includeAuth);

      switch (method.toUpperCase()) {
        case 'GET':
          response = await _httpClient
              .get(uri, headers: headers)
              .timeout(timeoutDuration);
          break;
        case 'POST':
          response = await _httpClient
              .post(
                uri,
                headers: headers,
                body: jsonEncode(body),
              )
              .timeout(timeoutDuration);
          break;
        case 'PUT':
          response = await _httpClient
              .put(
                uri,
                headers: headers,
                body: jsonEncode(body),
              )
              .timeout(timeoutDuration);
          break;
        case 'DELETE':
          response = await _httpClient
              .delete(uri, headers: headers)
              .timeout(timeoutDuration);
          break;
        default:
          throw UnsupportedError('Method $method is not supported');
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
        print('API Response (${response.statusCode}): $jsonResponse');
        return fromJson(jsonResponse);
      } else {
        print('API Error (${response.statusCode}): ${response.body}');
        final errorResponse = jsonDecode(response.body) as Map<String, dynamic>;
        throw ApiException(
          statusCode: response.statusCode,
          message: errorResponse['message'] ?? 'An error occurred',
          errors: errorResponse['errors'] as Map<String, dynamic>?,
        );
      }
    } on http.ClientException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    } on FormatException catch (e) {
      throw ApiException(
        statusCode: -1,
        message: 'Invalid response format: ${e.message}',
      );
    }
  }

  // ==================== AUTH ENDPOINTS ====================

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) {
    return _makeRequest(
      'POST',
      '/auth/register',
      (json) => AuthResponse.fromJson(json as Map<String, dynamic>),
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      includeAuth: false,
    );
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) {
    return _makeRequest(
      'POST',
      '/auth/login',
      (json) => AuthResponse.fromJson(json as Map<String, dynamic>),
      body: {
        'email': email,
        'password': password,
      },
      includeAuth: false,
    );
  }

  Future<ApiResponse<dynamic>> logout() {
    return _makeRequest(
      'POST',
      '/auth/logout',
      (json) => ApiResponse.fromJson(json as Map<String, dynamic>, null),
      includeAuth: true,
    );
  }

  Future<ApiResponse<User>> getCurrentUser() {
    return _makeRequest(
      'GET',
      '/auth/me',
      (json) => ApiResponse.fromJson(
        json as Map<String, dynamic>,
        (data) => User.fromJson(data as Map<String, dynamic>),
      ),
      includeAuth: true,
    );
  }

  Future<AuthResponse> refreshToken() {
    return _makeRequest(
      'POST',
      '/auth/refresh',
      (json) => AuthResponse.fromJson(json as Map<String, dynamic>),
      includeAuth: true,
    );
  }

  // ==================== USER MANAGEMENT ENDPOINTS ====================

  Future<ApiResponse<UsersPaginationResponse>> getAllUsers({
    int page = 1,
    int perPage = 15,
  }) {
    return _makeRequest(
      'GET',
      '/users',
      (json) => ApiResponse.fromJson(
        json as Map<String, dynamic>,
        (data) =>
            UsersPaginationResponse.fromJson(data as Map<String, dynamic>),
      ),
      queryParameters: {
        'page': page.toString(),
        'per_page': perPage.toString(),
      },
      includeAuth: true,
    );
  }

  Future<ApiResponse<User>> getUserById(int id) {
    return _makeRequest(
      'GET',
      '/users/$id',
      (json) => ApiResponse.fromJson(
        json as Map<String, dynamic>,
        (data) => User.fromJson(data as Map<String, dynamic>),
      ),
      includeAuth: true,
    );
  }

  Future<ApiResponse<User>> updateUser({
    required int id,
    required String name,
    required String email,
  }) {
    return _makeRequest(
      'PUT',
      '/users/$id',
      (json) => ApiResponse.fromJson(
        json as Map<String, dynamic>,
        (data) => User.fromJson(data as Map<String, dynamic>),
      ),
      body: {
        'name': name,
        'email': email,
      },
      includeAuth: true,
    );
  }

  Future<ApiResponse<dynamic>> deleteUser(int id) {
    return _makeRequest(
      'DELETE',
      '/users/$id',
      (json) => ApiResponse.fromJson(json as Map<String, dynamic>, null),
      includeAuth: true,
    );
  }
}

// ==================== CUSTOM EXCEPTIONS ====================

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final Map<String, dynamic>? errors;

  ApiException({
    required this.statusCode,
    required this.message,
    this.errors,
  });

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class NetworkException implements Exception {
  final String message;

  NetworkException(this.message);

  @override
  String toString() => 'NetworkException: $message';
}
