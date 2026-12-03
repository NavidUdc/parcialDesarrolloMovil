import '../../core/constants/api_config.dart';
import '../../core/network/api_client.dart';
import '../models/user_model.dart';

class UserService {
  const UserService(this._client);

  final ApiClient _client;

  Future<List<UserModel>> getAll() async {
    final data = await _client.get(
      ApiConfig.usersPath,
      requiresAuth: true,
    );
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(UserModel.fromJson)
          .toList();
    }
    return const [];
  }

  Future<UserModel> getById(String id) async {
    final data = await _client.get(
      ApiConfig.userByIdPath(id),
      requiresAuth: true,
    );
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  Future<UserModel> create(CreateUserRequest request) async {
    final data = await _client.post(
      ApiConfig.usersPath,
      body: request.toJson(),
    );
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  Future<UserModel> update(String id, UpdateUserRequest request) async {
    final data = await _client.put(
      ApiConfig.userByIdPath(id),
      body: request.toJson(),
      requiresAuth: true,
    );
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(String id) {
    return _client.delete(
      ApiConfig.userByIdPath(id),
      requiresAuth: true,
    );
  }
}
