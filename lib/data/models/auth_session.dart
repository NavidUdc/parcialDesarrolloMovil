import 'user_enums.dart';

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.issuedAt,
  });

  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final String userId;
  final String name;
  final String email;
  final UserRole role;
  final DateTime issuedAt;

  bool get canReadUsers =>
      role == UserRole.admin || role == UserRole.reviewer;

  bool get canManageUsers => role == UserRole.admin;

  DateTime get expiresAt => issuedAt.add(Duration(seconds: expiresIn));

  bool get isExpired =>
      expiresIn > 0 && DateTime.now().isAfter(expiresAt);

  factory AuthSession.fromLoginJson(
    Map<String, dynamic> json, {
    DateTime? issuedAt,
  }) {
    return AuthSession(
      accessToken: json['accessToken']?.toString() ?? '',
      tokenType: json['tokenType']?.toString() ?? 'Bearer',
      expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 0,
      userId: json['userId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: UserRole.fromApi(json['role']?.toString()),
      issuedAt: issuedAt ?? DateTime.now(),
    );
  }

  factory AuthSession.fromStorageJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['accessToken']?.toString() ?? '',
      tokenType: json['tokenType']?.toString() ?? 'Bearer',
      expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 0,
      userId: json['userId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: UserRole.fromApi(json['role']?.toString()),
      issuedAt: DateTime.tryParse(json['issuedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toStorageJson() => {
        'accessToken': accessToken,
        'tokenType': tokenType,
        'expiresIn': expiresIn,
        'userId': userId,
        'name': name,
        'email': email,
        'role': role.apiValue,
        'issuedAt': issuedAt.toIso8601String(),
      };
}
