class ApiConfig {
  const ApiConfig._();

  static const String baseUrl =
      'https://users-viajes-management-spring-boot.onrender.com';

  static const String healthPath = '/health';
  static const String loginPath = '/api/auth/login';
  static const String usersPath = '/api/users';
  static const String vuelosPath = '/api/vuelos';

  static String userByIdPath(String id) => '$usersPath/$id';
  static String vueloByIdPath(String id) => '$vuelosPath/$id';
  static String vuelosByUsuarioPath(String usuarioId) =>
      '$vuelosPath/usuario/$usuarioId';

  /// Render free tier can take ~30s on cold start.
  static const Duration requestTimeout = Duration(seconds: 45);
}
