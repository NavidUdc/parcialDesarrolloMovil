import '../../core/constants/api_config.dart';
import '../../core/network/api_client.dart';
import '../models/vuelo_model.dart';

class VueloService {
  const VueloService(this._client);

  final ApiClient _client;

  Future<List<VueloModel>> getAll() async {
    final data = await _client.get(ApiConfig.vuelosPath);
    return _parseList(data);
  }

  Future<List<VueloModel>> getByUsuarioId(String usuarioId) async {
    final data = await _client.get(ApiConfig.vuelosByUsuarioPath(usuarioId));
    return _parseList(data);
  }

  Future<VueloModel> getById(String id) async {
    final data = await _client.get(ApiConfig.vueloByIdPath(id));
    return VueloModel.fromJson(data as Map<String, dynamic>);
  }

  Future<VueloModel> create(VueloPayload payload) async {
    final data = await _client.post(
      ApiConfig.vuelosPath,
      body: payload.toJson(includeId: true),
    );
    return VueloModel.fromJson(data as Map<String, dynamic>);
  }

  Future<VueloModel> update(String id, VueloPayload payload) async {
    final data = await _client.put(
      ApiConfig.vueloByIdPath(id),
      body: payload.toJson(),
    );
    return VueloModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(String id) {
    return _client.delete(ApiConfig.vueloByIdPath(id));
  }

  List<VueloModel> _parseList(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(VueloModel.fromJson)
          .toList();
    }
    return const [];
  }
}
