import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../data/models/user_enums.dart';
import '../../data/models/user_model.dart';
import '../providers/users_provider.dart';

class UserFormScreen extends StatefulWidget {
  const UserFormScreen({super.key, this.existingUser});

  final UserModel? existingUser;

  bool get isEditing => existingUser != null;

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _idController;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();
  late UserRole _selectedRole;
  late UserStatus _selectedStatus;

  @override
  void initState() {
    super.initState();
    final user = widget.existingUser;
    _idController = TextEditingController(
      text: user?.id ?? const Uuid().v4(),
    );
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _selectedRole = user?.role ?? UserRole.member;
    _selectedStatus = user?.status ?? UserStatus.pending;
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<UsersProvider>();
    UserModel? result;

    if (widget.isEditing) {
      result = await provider.updateUser(
        widget.existingUser!.id,
        UpdateUserRequest(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          role: _selectedRole,
          status: _selectedStatus,
        ),
      );
    } else {
      result = await provider.createUser(
        CreateUserRequest(
          id: _idController.text,
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          role: _selectedRole,
        ),
      );
    }

    if (!mounted) return;
    if (result != null) {
      Navigator.of(context).pop(true);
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
    final isSubmitting = context.watch<UsersProvider>().isSubmitting;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar usuario' : 'Nuevo usuario'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _idController,
                        enabled: !widget.isEditing,
                        decoration: InputDecoration(
                          labelText: 'ID de usuario',
                          prefixIcon: const Icon(Icons.badge_outlined),
                          suffixIcon: widget.isEditing
                              ? null
                              : IconButton(
                                  onPressed: () =>
                                      _idController.text = const Uuid().v4(),
                                  icon: const Icon(Icons.refresh),
                                ),
                        ),
                        validator: (v) =>
                            AppValidators.requiredField(v, 'El ID'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre completo',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) =>
                            AppValidators.minLength(v, 3, 'El nombre'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Correo electrónico',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: AppValidators.email,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: widget.isEditing
                              ? 'Nueva contraseña (opcional)'
                              : 'Contraseña (mínimo 8 caracteres)',
                          prefixIcon: const Icon(Icons.lock_outline),
                        ),
                        validator: (v) => AppValidators.password(
                          v,
                          isOptional: widget.isEditing,
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<UserRole>(
                        initialValue: _selectedRole,
                        decoration: const InputDecoration(
                          labelText: 'Rol',
                          prefixIcon: Icon(Icons.security_outlined),
                        ),
                        items: UserRole.values
                            .map(
                              (role) => DropdownMenuItem(
                                value: role,
                                child: Text('${role.label} (${role.apiValue})'),
                              ),
                            )
                            .toList(),
                        onChanged: (role) {
                          if (role != null) setState(() => _selectedRole = role);
                        },
                      ),
                      if (widget.isEditing) ...[
                        const SizedBox(height: 14),
                        DropdownButtonFormField<UserStatus>(
                          initialValue: _selectedStatus,
                          decoration: const InputDecoration(
                            labelText: 'Estado de la cuenta',
                            prefixIcon: Icon(Icons.verified_user_outlined),
                          ),
                          items: UserStatus.values
                              .map(
                                (status) => DropdownMenuItem(
                                  value: status,
                                  child: Text(
                                    '${status.label} (${status.apiValue})',
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (status) {
                            if (status != null) {
                              setState(() => _selectedStatus = status);
                            }
                          },
                        ),
                      ],
                      const SizedBox(height: 22),
                      FilledButton(
                        onPressed: isSubmitting ? null : _submit,
                        child: isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                widget.isEditing
                                    ? 'Guardar cambios'
                                    : 'Crear usuario',
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
