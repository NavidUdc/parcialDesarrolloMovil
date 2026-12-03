class AppValidators {
  const AppValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label es obligatorio';
    }
    return null;
  }

  static String? minLength(String? value, int min, String label) {
    final requiredError = requiredField(value, label);
    if (requiredError != null) return requiredError;
    if (value!.trim().length < min) {
      return '$label debe tener al menos $min caracteres';
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = requiredField(value, 'El correo');
    if (requiredError != null) return requiredError;
    if (!_emailRegex.hasMatch(value!.trim())) {
      return 'Ingresa un correo electrónico válido';
    }
    return null;
  }

  static String? password(String? value, {bool isOptional = false}) {
    final trimmed = value?.trim() ?? '';
    if (isOptional && trimmed.isEmpty) return null;
    if (trimmed.isEmpty) return 'La contraseña es obligatoria';
    if (trimmed.length < 8) {
      return 'La contraseña debe tener al menos 8 caracteres';
    }
    return null;
  }

  static String? nonNegativeDouble(String? value, String label) {
    final requiredError = requiredField(value, label);
    if (requiredError != null) return requiredError;
    final parsed = double.tryParse(value!.trim().replaceAll(',', '.'));
    if (parsed == null) return 'Ingresa un número válido';
    if (parsed < 0) return '$label no puede ser negativo';
    return null;
  }
}
