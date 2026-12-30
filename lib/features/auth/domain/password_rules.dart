enum PasswordStrength { empty, weak, medium, strong }

abstract final class PasswordRules {
  static const int minLength = 10;

  static int classCount(String password) {
    int count = 0;
    if (RegExp('[a-z]').hasMatch(password)) count += 1;
    if (RegExp('[A-Z]').hasMatch(password)) count += 1;
    if (RegExp(r'\d').hasMatch(password)) count += 1;
    if (RegExp('[^A-Za-z0-9]').hasMatch(password)) count += 1;
    return count;
  }

  static bool isReasonable(String password) {
    return password.length >= minLength && classCount(password) >= 3;
  }

  static PasswordStrength strength(String password) {
    if (password.isEmpty) {
      return PasswordStrength.empty;
    }
    final int classes = classCount(password);
    if (password.length < minLength || classes < 2) {
      return PasswordStrength.weak;
    }
    if (classes == 2 || password.length < 12) {
      return PasswordStrength.medium;
    }
    return PasswordStrength.strong;
  }

  static bool isValidEmail(String email) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim());
  }
}
