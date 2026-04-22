class AppValidators {
  static String? requiredField(String? value, {String label = 'Field'}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label is required';
    return null;
  }

  static String? requiredText(String? value, String label) {
    return requiredField(value, label: label);
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
    if (!ok) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.trim().isEmpty) return 'Password is required';
    if (text.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? username(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Username is required';
    if (text.length < 3) return 'Username must be at least 3 characters';
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(text)) {
      return 'Use only letters, numbers, and underscore';
    }
    return null;
  }

  static String? phoneOptional(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!RegExp(r'^[0-9+\-\s]{8,20}$').hasMatch(text)) {
      return 'Enter a valid phone number';
    }
    return null;
  }
}