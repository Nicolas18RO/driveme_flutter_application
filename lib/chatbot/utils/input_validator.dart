class InputValidator {
  /// Alineado con el límite enviado a Gemini (menos consumo / errores).
  static const int maxLength = 300;

  static bool isNonEmpty(String text) => text.trim().isNotEmpty;

  static bool isValidUserMessage(String text) {
    final t = text.trim();
    return t.isNotEmpty && t.length <= maxLength;
  }
}
