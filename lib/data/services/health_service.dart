import '../../core/constants/api_config.dart';
import '../../core/network/api_client.dart';
import '../models/health_status.dart';

class HealthService {
  const HealthService(this._client);

  final ApiClient _client;

  Future<HealthStatus> checkHealth() async {
    final data = await _client.get(ApiConfig.healthPath);
    if (data is Map<String, dynamic>) {
      return HealthStatus.fromJson(data);
    }
    return const HealthStatus(status: 'UNKNOWN', name: '', version: '');
  }
}
