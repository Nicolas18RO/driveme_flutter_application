class InputValidator {
  static const int maxLength = 2000;

  static bool isNonEmpty(String text) => text.trim().isNotEmpty;

  static bool isValidUserMessage(String text) {
    final t = text.trim();
    return t.isNotEmpty && t.length <= maxLength;
  }
}
