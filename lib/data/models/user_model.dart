import 'user_enums.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final UserStatus status;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: UserRole.fromApi(json['role']?.toString()),
      status: UserStatus.fromApi(json['status']?.toString()),
    );
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    UserStatus? status,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
    );
  }
}

class CreateUserRequest {
  const CreateUserRequest({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final UserRole role;

  Map<String, dynamic> toJson() => {
        'id': id.trim(),
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'role': role.apiValue,
      };
}

class UpdateUserRequest {
  const UpdateUserRequest({
    required this.name,
    required this.email,
    this.password,
    required this.role,
    required this.status,
  });

  final String name;
  final String email;
  final String? password;
  final UserRole role;
  final UserStatus status;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name.trim(),
      'email': email.trim(),
      'role': role.apiValue,
      'status': status.apiValue,
    };
    if (password != null && password!.trim().isNotEmpty) {
      map['password'] = password!.trim();
    }
    return map;
  }
}
