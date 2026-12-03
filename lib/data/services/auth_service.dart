import '../../core/constants/api_config.dart';
import '../../core/network/api_client.dart';
import '../models/auth_session.dart';

class AuthService {
  const AuthService(this._client);

  final ApiClient _client;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final data = await _client.post(
      ApiConfig.loginPath,
      body: {
        'email': email.trim(),
        'password': password,
      },
    );
    return AuthSession.fromLoginJson(data as Map<String, dynamic>);
  }
}
