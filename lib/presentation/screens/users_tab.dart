import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/user_enums.dart';
import '../../data/models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/users_provider.dart';
import '../widgets/empty_error_state.dart';
import '../widgets/status_badge.dart';
import 'user_form_screen.dart';

class UsersTab extends StatelessWidget {
  const UsersTab({super.key});

  Future<void> _activateUser(BuildContext context, UserModel user) async {
    final provider = context.read<UsersProvider>();
    final updated = await provider.updateUser(
      user.id,
      UpdateUserRequest(
        name: user.name,
        email: user.email,
        role: user.role,
        status: UserStatus.active,
      ),
    );
    if (!context.mounted) return;
    if (updated != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Usuario ${updated.name} activado.')),
      );
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage!),
          backgroundColor: AppTheme.coral,
        ),
      );
    }
  }

  Future<void> _editUser(BuildContext context, UserModel user) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => UserFormScreen(existingUser: user)),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuario actualizado.')),
      );
    }
  }

  Future<void> _deleteUser(BuildContext context, UserModel user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar usuario'),
        content: Text(
          '¿Seguro que deseas eliminar a "${user.name}" (${user.email})? También se eliminarán sus vuelos asociados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.coral),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;

    final provider = context.read<UsersProvider>();
    final ok = await provider.deleteUser(user.id);
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Usuario ${user.name} eliminado.')),
      );
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage!),
          backgroundColor: AppTheme.coral,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final session = auth.session;

    if (!auth.isAuthenticated || session == null) {
      return EmptyErrorState(
        icon: Icons.lock_outline,
        title: 'Autenticación requerida',
        subtitle:
            'Inicia sesión con una cuenta ADMIN o REVIEWER para consultar el directorio de usuarios.',
        actionLabel: 'Ir a iniciar sesión',
        onAction: auth.logout,
      );
    }

    if (!session.canReadUsers) {
      return EmptyErrorState(
        icon: Icons.shield_outlined,
        title: 'Acceso restringido por rol',
        subtitle:
            'Tu rol actual (${session.role.apiValue}) no tiene permisos para listar usuarios. Se requiere ADMIN o REVIEWER.',
      );
    }

    final usersProvider = context.watch<UsersProvider>();
    final users = usersProvider.filteredUsers;

    return RefreshIndicator(
      onRefresh: usersProvider.loadUsers,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    onChanged: usersProvider.setSearchQuery,
                    decoration: const InputDecoration(
                      hintText: 'Buscar por nombre, correo, rol o ID...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          selected: usersProvider.statusFilter == null,
                          label: const Text('TODOS'),
                          onSelected: (_) => usersProvider.setStatusFilter(null),
                        ),
                        const SizedBox(width: 8),
                        ...UserStatus.values.map(
                          (status) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              selected: usersProvider.statusFilter == status,
                              label: Text(status.apiValue),
                              onSelected: (_) =>
                                  usersProvider.setStatusFilter(status),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (usersProvider.isLoading && usersProvider.allUsers.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (usersProvider.errorMessage != null &&
              usersProvider.allUsers.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyErrorState(
                icon: Icons.error_outline,
                title: 'No se pudieron cargar los usuarios',
                subtitle: usersProvider.errorMessage!,
                actionLabel: 'Reintentar',
                isError: true,
                onAction: usersProvider.loadUsers,
              ),
            )
          else if (users.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyErrorState(
                icon: Icons.group_off_outlined,
                title: 'Sin resultados',
                subtitle: 'No hay usuarios que coincidan con el filtro actual.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
              sliver: SliverList.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  final statusColor =
                      AppTheme.userStatusColor(user.status.apiValue);
                  final isCurrentUser = user.id == session.userId;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: AppTheme.navyPrimary
                                    .withValues(alpha: 0.1),
                                child: Text(
                                  user.name.isNotEmpty
                                      ? user.name[0].toUpperCase()
                                      : 'U',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.navyPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            user.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.navyPrimary,
                                            ),
                                          ),
                                        ),
                                        if (isCurrentUser) ...[
                                          const SizedBox(width: 6),
                                          const Text(
                                            '(Tú)',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.skyAccent,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(
                                      user.email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.slateMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              StatusBadge(
                                label: user.role.apiValue,
                                color: AppTheme.navyPrimary,
                                icon: Icons.security_outlined,
                              ),
                              StatusBadge(
                                label: user.status.apiValue,
                                color: statusColor,
                              ),
                            ],
                          ),
                          if (session.canManageUsers) ...[
                            const SizedBox(height: 10),
                            const Divider(height: 1, color: Color(0xFFE2E8F0)),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (user.status == UserStatus.pending)
                                  TextButton.icon(
                                    onPressed: usersProvider.isSubmitting
                                        ? null
                                        : () => _activateUser(context, user),
                                    icon: const Icon(
                                      Icons.check_circle_outline,
                                      size: 18,
                                      color: AppTheme.emerald,
                                    ),
                                    label: const Text(
                                      'Activar',
                                      style: TextStyle(color: AppTheme.emerald),
                                    ),
                                  ),
                                TextButton.icon(
                                  onPressed: usersProvider.isSubmitting
                                      ? null
                                      : () => _editUser(context, user),
                                  icon:
                                      const Icon(Icons.edit_outlined, size: 18),
                                  label: const Text('Editar'),
                                ),
                                if (!isCurrentUser)
                                  TextButton.icon(
                                    onPressed: usersProvider.isSubmitting
                                        ? null
                                        : () => _deleteUser(context, user),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: AppTheme.coral,
                                    ),
                                    label: const Text(
                                      'Eliminar',
                                      style: TextStyle(color: AppTheme.coral),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
