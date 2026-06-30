class ValidatorHelper {
  static final RegExp _emailRegExp = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    } else if (!_emailRegExp.hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    } else if (value.length < 8) {
      return 'Password must be at least 8 characters long';
    } else if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    } else if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one digit';
    } else if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'Password must contain at least one special character';
    }
    return null;
  }

  static String? validateID(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter the ID number';
    } else if (value.length != 7) {
      return 'ID must be exactly 7 digits long';
    } else if (!RegExp(r'^\d{7}$').hasMatch(value)) {
      return 'ID must contain only 7 digits';
    }
    return null;
  }
}

bool isValidUrl(String url) {
  final urlPattern = r'^(http|https):\/\/([\w.]+\/?)\S*';
  final result = RegExp(urlPattern, caseSensitive: false).hasMatch(url);
  return result;
}
