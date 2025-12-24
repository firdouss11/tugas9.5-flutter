import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../models/users_pagination_response.dart';
import 'api_client.dart';

class UserService extends ChangeNotifier {
  final ApiClient apiClient;

  List<User> _users = [];
  User? _selectedUser;
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalUsers = 0;

  // Getters
  List<User> get users => _users;
  User? get selectedUser => _selectedUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalUsers => _totalUsers;

  UserService({required this.apiClient});

  Future<void> fetchAllUsers({int page = 1, int perPage = 15}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response =
          await apiClient.getAllUsers(page: page, perPage: perPage);

      if (response.success && response.data != null) {
        _users = response.data!.users;
        _currentPage = response.data!.meta.currentPage;
        _totalPages = response.data!.meta.lastPage;
        _totalUsers = response.data!.meta.total;
        _error = null;
      } else {
        _error = response.message;
      }
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to fetch users: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchUserById(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiClient.getUserById(id);

      if (response.success && response.data != null) {
        _selectedUser = response.data;
        _error = null;
      } else {
        _error = response.message;
      }
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to fetch user: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateUser({
    required int id,
    required String name,
    required String email,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiClient.updateUser(
        id: id,
        name: name,
        email: email,
      );

      if (response.success && response.data != null) {
        // Update user in list
        final index = _users.indexWhere((user) => user.id == id);
        if (index != -1) {
          _users[index] = response.data!;
        }
        // Update selected user
        if (_selectedUser?.id == id) {
          _selectedUser = response.data;
        }
        _error = null;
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
      _error = 'Failed to update user: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteUser(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await apiClient.deleteUser(id);

      if (response.success) {
        // Remove user from list
        _users.removeWhere((user) => user.id == id);
        if (_selectedUser?.id == id) {
          _selectedUser = null;
        }
        _error = null;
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
      _error = 'Failed to delete user: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelectedUser() {
    _selectedUser = null;
    notifyListeners();
  }
}
