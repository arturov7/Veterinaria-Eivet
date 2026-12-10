class AdminValidators {
  static double? parseDecimal(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

  static String? required(String? v, [String label = 'Este campo']) =>
      v == null || v.trim().isEmpty ? '$label es obligatorio.' : null;
  static String? email(String? v) =>
      v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())
      ? 'Correo electrónico no válido.'
      : null;

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final value = v.trim();
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^[+]?[-()\s\d]+$').hasMatch(value) ||
        digits.length < 7 ||
        digits.length > 15) {
      return 'Ingresa un teléfono válido (7 a 15 dígitos).';
    }
    return null;
  }

  static String? positiveDecimal(String? v, [String label = 'El valor']) {
    if (v == null || v.trim().isEmpty) return null;
    final value = parseDecimal(v);
    if (value == null) return '$label debe ser un número.';
    if (!value.isFinite || value <= 0) return '$label debe ser mayor que cero.';
    return null;
  }

  static String? personName(String? v, [String label = 'El nombre']) {
    final requiredError = required(v, label);
    if (requiredError != null) return requiredError;
    if (!RegExp(r"^[\p{L}][\p{L} .'-]*$", unicode: true).hasMatch(v!.trim())) {
      return '$label solo puede contener letras, espacios, apóstrofos o guiones.';
    }
    return null;
  }

  static String? words(String? v, [String label = 'Este campo']) {
    if (v == null || v.trim().isEmpty) return null;
    final value = v.trim();
    if (!RegExp(
          r'^[\p{L}\p{N}][\p{L}\p{N} .\x27-]*$',
          unicode: true,
        ).hasMatch(value) ||
        !RegExp(r'\p{L}', unicode: true).hasMatch(value)) {
      return '$label debe contener texto válido (letras, números, espacios o guiones).';
    }
    return null;
  }
}
