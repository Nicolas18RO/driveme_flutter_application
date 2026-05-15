enum DetectedLanguage { spanish, english, unknown }

class LanguageDetector {
  static const _spanishIndicators = [
    'qué',
    'que',
    'cómo',
    'como',
    'dónde',
    'donde',
    'cuándo',
    'cuando',
    'por',
    'para',
    'con',
    'los',
    'las',
    'del',
    'una',
    'unos',
    'este',
    'esta',
    'es',
    'son',
    'hay',
    'quiero',
    'puedo',
    'tengo',
    'necesito',
    'hola',
    'gracias',
    'ayuda',
    'solicitar',
    'taxi',
    'viaje',
    'aplicación',
  ];

  static const _englishIndicators = [
    'what',
    'how',
    'where',
    'when',
    'why',
    'who',
    'which',
    'the',
    'and',
    'for',
    'with',
    'this',
    'that',
    'from',
    'are',
    'is',
    'can',
    'want',
    'need',
    'have',
    'help',
    'please',
    'thank',
    'request',
    'trip',
    'taxi',
    'app',
    'application',
    'hello',
    'hi',
  ];

  static DetectedLanguage detect(String text) {
    final lower = text.toLowerCase();
    final words = lower.split(RegExp(r'\s+'));

    var spanishScore = 0;
    var englishScore = 0;

    for (final word in words) {
      final clean = word.replaceAll(RegExp(r'[^\w]'), '');
      if (_spanishIndicators.contains(clean)) spanishScore++;
      if (_englishIndicators.contains(clean)) englishScore++;
    }

    if (RegExp(r'[áéíóúüñ¿¡]').hasMatch(text)) spanishScore += 3;

    if (spanishScore > englishScore) return DetectedLanguage.spanish;
    if (englishScore > spanishScore) return DetectedLanguage.english;
    return DetectedLanguage.unknown;
  }

  static String toCode(DetectedLanguage lang) {
    switch (lang) {
      case DetectedLanguage.spanish:
        return 'es';
      case DetectedLanguage.english:
        return 'en';
      case DetectedLanguage.unknown:
        return 'bilingual';
    }
  }

  static String toLabel(DetectedLanguage lang) {
    switch (lang) {
      case DetectedLanguage.spanish:
        return 'Spanish';
      case DetectedLanguage.english:
        return 'English';
      case DetectedLanguage.unknown:
        return 'Bilingual';
    }
  }
}
