class SellValidators {
  static String? requireMinLength(String value, int min, String message) {
    return value.trim().length < min ? message : null;
  }

  static String? requireNotEmpty(String value, String message) {
    return value.trim().isEmpty ? message : null;
  }

  static String? requireSelected(String? value, String message) {
    return value == null ? message : null;
  }

  static String? requirePhone07(String phone, String message) {
    final digitsOnly = phone.replaceAll(RegExp(r'\D'), '');
    if (!(digitsOnly.length == 10 && digitsOnly.startsWith('07'))) return message;
    return null;
  }
}


