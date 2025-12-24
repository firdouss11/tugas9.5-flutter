import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'api_client.dart';

class AuthService extends ChangeNotifier {
  static const String _tokenKey = 'access_token';
  static const String _userKey = 'user_data';

  final ApiClient apiClient;
  final FlutterSecureStorage _secureStorage;
  late SharedPreferences _prefs;

  User? _currentUser;
  String? _token;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  // Getters
  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _token != null;
  bool get isInitialized => _isInitialized;

  AuthService({
    required this.apiClient,
    FlutterSecureStorage? secureStorage,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadStoredToken();
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to initialize auth service: $e';
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> _loadStoredToken() async {
    try {
      _token = await _secureStorage.read(key: _tokenKey);
      if (_token != null) {
        apiClient.setToken(_token!);
        // Try to fetch current user
        await _fetchCurrentUser();
      }
    } catch (e) {
      _error = 'Failed to load stored token: $e';
    }
  }

  Future<void> _fetchCurrentUser() async {
    try {
      if (_token != null) {
        final response = await apiClient.getCurrentUser();
        if (response.success && response.data != null) {
          _currentUser = response.data;
        }
      }
    } catch (e) {
      _error = 'Failed to fetch current user: $e';
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiClient.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      if (response.success) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Registration failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiClient.login(
        email: email,
        password: password,
      );

      print(
          'Login response: ${response.success}, message: ${response.message}');
      print('Token: ${response.data?.accessToken}');
      print('User: ${response.data?.user}');

      if (response.success && response.data?.accessToken != null) {
        _token = response.data!.accessToken;
        _currentUser = response.data!.user;

        // Save token securely
        await _secureStorage.write(key: _tokenKey, value: _token!);
        apiClient.setToken(_token!);

        // Save user data to preferences
        if (_currentUser != null) {
          await _prefs.setString(_userKey, _currentUser!.toJson().toString());
        }

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        print('Login failed: ${response.message}');
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } on ApiException catch (e) {
      print('ApiException: ${e.message}');
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      print('Unexpected error: $e');
      _error = 'Unexpected error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> logout() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_token != null) {
        await apiClient.logout();
      }

      // Clear local storage
      _token = null;
      _currentUser = null;
      await _secureStorage.delete(key: _tokenKey);
      await _prefs.remove(_userKey);
      apiClient.clearToken();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Logout failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> refreshToken() async {
    try {
      if (_token == null) {
        return false;
      }

      final response = await apiClient.refreshToken();

      if (response.success && response.data?.accessToken != null) {
        _token = response.data!.accessToken;
        await _secureStorage.write(key: _tokenKey, value: _token!);
        apiClient.setToken(_token!);
        notifyListeners();
        return true;
      } else {
        _error = 'Token refresh failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Token refresh error: $e';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
