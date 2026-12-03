enum UserRole {
  admin('ADMIN', 'Administrador'),
  member('MEMBER', 'Miembro'),
  reviewer('REVIEWER', 'Revisor');

  const UserRole(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static UserRole fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return UserRole.values.firstWhere(
      (role) => role.apiValue == normalized,
      orElse: () => UserRole.member,
    );
  }
}

enum UserStatus {
  active('ACTIVE', 'Activo'),
  pending('PENDING', 'Pendiente'),
  inactive('INACTIVE', 'Inactivo'),
  blocked('BLOCKED', 'Bloqueado');

  const UserStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static UserStatus fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return UserStatus.values.firstWhere(
      (status) => status.apiValue == normalized,
      orElse: () => UserStatus.pending,
    );
  }
}
