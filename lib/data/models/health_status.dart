class HealthStatus {
  const HealthStatus({
    required this.status,
    required this.name,
    required this.version,
  });

  final String status;
  final String name;
  final String version;

  bool get isUp => status.toUpperCase() == 'UP';

  factory HealthStatus.fromJson(Map<String, dynamic> json) {
    return HealthStatus(
      status: json['status']?.toString() ?? 'UNKNOWN',
      name: json['name']?.toString() ?? '',
      version: json['version']?.toString() ?? '',
    );
  }
}
