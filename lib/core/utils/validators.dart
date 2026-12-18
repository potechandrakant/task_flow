class Validators {
  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email is required';
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(text)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Password is required';
    if (text.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  static String? requiredName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Full name is required';
    if (text.length > 80) return 'Name must be 80 characters or fewer';
    return null;
  }

  static String? taskTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Task title is required';
    if (text.length > 120) return 'Title must be 120 characters or fewer';
    return null;
  }

  static String? taskDescription(String? value) {
    final text = value?.trim() ?? '';
    if (text.length > 1000) {
      return 'Description must be 1000 characters or fewer';
    }
    return null;
  }
}
