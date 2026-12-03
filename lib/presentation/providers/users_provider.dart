import 'package:flutter/foundation.dart';

import '../../core/network/api_exception.dart';
import '../../data/models/user_enums.dart';
import '../../data/models/user_model.dart';
import '../../data/services/user_service.dart';

class UsersProvider extends ChangeNotifier {
  UsersProvider(this._userService);

  final UserService _userService;

  List<UserModel> _users = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String _searchQuery = '';
  UserStatus? _statusFilter;

  List<UserModel> get allUsers => _users;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  UserStatus? get statusFilter => _statusFilter;

  List<UserModel> get filteredUsers {
    final query = _searchQuery.trim().toLowerCase();
    return _users.where((user) {
      if (_statusFilter != null && user.status != _statusFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return user.name.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query) ||
          user.id.toLowerCase().contains(query) ||
          user.role.label.toLowerCase().contains(query);
    }).toList();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setStatusFilter(UserStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  Future<void> loadUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _userService.getAll();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'No se pudieron cargar los usuarios.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel?> createUser(CreateUserRequest request) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _userService.create(request);
      _users = [created, ..._users];
      return created;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo crear el usuario.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<UserModel?> updateUser(String id, UpdateUserRequest request) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _userService.update(id, request);
      _users = [
        for (final u in _users)
          if (u.id == id) updated else u,
      ];
      return updated;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo actualizar el usuario.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteUser(String id) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _userService.delete(id);
      _users = _users.where((u) => u.id != id).toList();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo eliminar el usuario.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void reset() {
    _users = [];
    _searchQuery = '';
    _statusFilter = null;
    _errorMessage = null;
    notifyListeners();
  }
}
