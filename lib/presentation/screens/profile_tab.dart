import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/api_config.dart';
import '../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/users_provider.dart';
import '../providers/vuelos_provider.dart';
import '../widgets/status_badge.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _handleLogout(BuildContext context) async {
    context.read<VuelosProvider>().reset();
    context.read<UsersProvider>().reset();
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final session = auth.session;
    final health = auth.healthStatus;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: session != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: AppTheme.navyPrimary,
                            child: Text(
                              session.name.isNotEmpty
                                  ? session.name[0].toUpperCase()
                                  : 'U',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  session.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.navyPrimary,
                                  ),
                                ),
                                Text(
                                  session.email,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: AppTheme.slateMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          StatusBadge(
                            label: 'ROL: ${session.role.apiValue}',
                            color: AppTheme.navyPrimary,
                            icon: Icons.security_outlined,
                          ),
                          const StatusBadge(
                            label: 'JWT ACTIVO',
                            color: AppTheme.emerald,
                            icon: Icons.verified_outlined,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 12),
                      _InfoRow('ID de usuario', session.userId),
                      _InfoRow('Tipo de token', session.tokenType),
                      _InfoRow(
                        'Permisos usuarios',
                        session.canManageUsers
                            ? 'Lectura, edición y eliminación'
                            : session.canReadUsers
                                ? 'Solo lectura'
                                : 'Sin acceso al directorio',
                      ),
                    ],
                  )
                : const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Modo invitado',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.navyPrimary,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Puedes consultar y gestionar vuelos públicos. Inicia sesión para acceder a tu perfil y al módulo de usuarios según tu rol.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppTheme.slateMuted,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.dns_outlined,
                      color: AppTheme.navyPrimary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Estado del servidor API',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navyPrimary,
                      ),
                    ),
                    const Spacer(),
                    StatusBadge(
                      label: health?.status ?? 'UNKNOWN',
                      color: health?.isUp == true
                          ? AppTheme.emerald
                          : AppTheme.amber,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _InfoRow('URL base', ApiConfig.baseUrl),
                _InfoRow('Servicio', health?.name ?? '-'),
                _InfoRow('Versión', health?.version ?? '-'),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: auth.isCheckingHealth ? null : auth.checkHealth,
                  icon: auth.isCheckingHealth
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                  label: const Text('Verificar conexión (/health)'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor:
                session != null ? AppTheme.coral : AppTheme.navyPrimary,
          ),
          onPressed: () => _handleLogout(context),
          icon: Icon(session != null ? Icons.logout : Icons.login),
          label: Text(
            session != null ? 'Cerrar sesión' : 'Iniciar sesión',
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.slateMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.navyPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
