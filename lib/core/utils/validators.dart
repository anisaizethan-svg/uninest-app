class Validators {
  static String? requiredField(String? value, {String fieldName = 'Field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? email(String? value) {
    final required = requiredField(value, fieldName: 'Email');
    if (required != null) return required;
    final emailPattern = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!emailPattern.hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    final required = requiredField(value, fieldName: 'Password');
    if (required != null) return required;
    if (value!.trim().length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? numeric(String? value, {String fieldName = 'Value'}) {
    final required = requiredField(value, fieldName: fieldName);
    if (required != null) return required;
    final parsed = num.tryParse(value!.trim());
    if (parsed == null) {
      return '$fieldName must be numeric';
    }
    if (parsed < 0) {
      return '$fieldName must be positive';
    }
    return null;
  }

  static String? minLength(
    String? value, {
    required int length,
    required String fieldName,
  }) {
    final required = requiredField(value, fieldName: fieldName);
    if (required != null) return required;
    if (value!.trim().length < length) {
      return '$fieldName must be at least $length characters';
    }
    return null;
  }
}
