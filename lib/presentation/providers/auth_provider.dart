import 'package:flutter/foundation.dart';

import '../../core/network/api_exception.dart';
import '../../data/models/auth_session.dart';
import '../../data/models/health_status.dart';
import '../../data/models/user_enums.dart';
import '../../data/models/user_model.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/health_service.dart';
import '../../data/services/session_storage.dart';
import '../../data/services/user_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this._authService,
    required this._userService,
    required this._healthService,
    required this._sessionStorage,
  });

  final AuthService _authService;
  final UserService _userService;
  final HealthService _healthService;
  final SessionStorage _sessionStorage;

  AuthSession? _session;
  HealthStatus? _healthStatus;
  bool _isInitialized = false;
  bool _isGuestMode = false;
  bool _isLoading = false;
  bool _isCheckingHealth = false;
  String? _errorMessage;

  AuthSession? get session => _session;
  HealthStatus? get healthStatus => _healthStatus;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _session != null && !_session!.isExpired;
  bool get isGuestMode => _isGuestMode;
  bool get canEnterApp => isAuthenticated || _isGuestMode;
  bool get isLoading => _isLoading;
  bool get isCheckingHealth => _isCheckingHealth;
  String? get errorMessage => _errorMessage;
  String? get token => isAuthenticated ? _session?.accessToken : null;

  Future<void> initialize() async {
    if (_isInitialized) return;
    _session = await _sessionStorage.load();
    _isInitialized = true;
    notifyListeners();
    await checkHealth();
  }

  Future<void> checkHealth() async {
    _isCheckingHealth = true;
    notifyListeners();
    try {
      _healthStatus = await _healthService.checkHealth();
    } catch (_) {
      _healthStatus = const HealthStatus(
        status: 'DOWN',
        name: 'users-management',
        version: '-',
      );
    } finally {
      _isCheckingHealth = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final session = await _authService.login(
        email: email,
        password: password,
      );
      _session = session;
      _isGuestMode = false;
      await _sessionStorage.save(session);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo iniciar sesión.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel?> register({
    required String id,
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _userService.create(
        CreateUserRequest(
          id: id,
          name: name,
          email: email,
          password: password,
          role: role,
        ),
      );
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo completar el registro.';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void enterGuestMode() {
    _isGuestMode = true;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> logout() async {
    _session = null;
    _isGuestMode = false;
    _errorMessage = null;
    await _sessionStorage.clear();
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}
