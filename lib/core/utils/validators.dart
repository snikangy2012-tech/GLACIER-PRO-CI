/// Common validation utilities
class Validators {
  /// Email validation
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email est requis';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Email invalide';
    }

    return null;
  }

  /// Password validation
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mot de passe est requis';
    }

    if (value.length < 6) {
      return 'Le mot de passe doit contenir au moins 6 caractères';
    }

    return null;
  }

  /// Required field validation
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? "Ce champ"} est requis';
    }
    return null;
  }

  /// Phone number validation (Côte d'Ivoire format)
  static String? phoneCI(String? value) {
    if (value == null || value.isEmpty) {
      return 'Numéro de téléphone est requis';
    }

    // Format: +225 XX XX XX XX XX or XX XX XX XX XX
    final phoneRegex = RegExp(
      r'^(\+225)?[0-9]{10}$',
    );

    final cleanValue = value.replaceAll(RegExp(r'[\s-]'), '');

    if (!phoneRegex.hasMatch(cleanValue)) {
      return 'Numéro de téléphone invalide (format: +225 XX XX XX XX XX)';
    }

    return null;
  }

  /// Numeric validation
  static String? numeric(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? "Ce champ"} est requis';
    }

    if (double.tryParse(value) == null) {
      return '${fieldName ?? "Ce champ"} doit être un nombre';
    }

    return null;
  }

  /// Positive number validation
  static String? positiveNumber(String? value, {String? fieldName}) {
    final numericError = numeric(value, fieldName: fieldName);
    if (numericError != null) return numericError;

    if (double.parse(value!) <= 0) {
      return '${fieldName ?? "Ce champ"} doit être positif';
    }

    return null;
  }

  /// Min length validation
  static String? minLength(String? value, int min, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? "Ce champ"} est requis';
    }

    if (value.length < min) {
      return '${fieldName ?? "Ce champ"} doit contenir au moins $min caractères';
    }

    return null;
  }

  /// Max length validation
  static String? maxLength(String? value, int max, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.length > max) {
      return '${fieldName ?? "Ce champ"} ne peut pas dépasser $max caractères';
    }

    return null;
  }
}
