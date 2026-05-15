import 'package:flutter_dotenv/flutter_dotenv.dart';

class ChatbotConfig {
  static String get geminiApiKey => dotenv.env['GEMINI_API_KEY']?.trim() ?? '';

  static String get geminiModel =>
      dotenv.env['GEMINI_MODEL']?.trim().isNotEmpty == true
          ? dotenv.env['GEMINI_MODEL']!.trim()
          : 'gemini-2.0-flash-lite';

  static int get maxTokens =>
      int.tryParse(dotenv.env['GEMINI_MAX_TOKENS'] ?? '320') ?? 320;

  static double get temperature =>
      double.tryParse(dotenv.env['GEMINI_TEMPERATURE'] ?? '0.2') ?? 0.2;

  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  static const Duration requestTimeout = Duration(seconds: 8);

  /// Menos mensajes = menos tokens de entrada (prueba / cuota).
  static const int maxConversationHistory = 4;

  static bool get isConfigured => geminiApiKey.isNotEmpty;
}