import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:drive_me_application_v02/chatbot/config/chatbot_config.dart';
import 'package:drive_me_application_v02/chatbot/data/models/chat_message.dart';
import 'package:drive_me_application_v02/chatbot/data/models/gemini_request.dart';
import 'package:drive_me_application_v02/chatbot/data/services/language_detector.dart';
import 'package:drive_me_application_v02/chatbot/domain/prompts/system_prompt.dart';

class GeminiService {
  GeminiService({http.Client? httpClient})
      : _client = httpClient ?? http.Client();

  final http.Client _client;

  void dispose() {
    _client.close();
  }

  /// [conversationHistory] incluye el mensaje actual del usuario al final;
  /// se excluye del historial enviado a la API para evitar duplicados.
  Future<GeminiResponse> sendMessage({
    required String userMessage,
    required List<ChatMessage> conversationHistory,
    DetectedLanguage? detectedLanguage,
  }) async {
    if (!ChatbotConfig.isConfigured) {
      return GeminiResponse.error('API not configured');
    }

    final trimmed = userMessage.trim();

    if (trimmed.isEmpty) {
      return GeminiResponse.error('Empty message');
    }

    if (trimmed.length > 500) {
      return GeminiResponse.error('Message too long');
    }

    final lang = detectedLanguage ?? LanguageDetector.detect(trimmed);

    /// Prompt simplificado para reducir consumo de tokens
    final systemPrompt = DriveMeSystemPrompt.build(
      detectedLanguage: LanguageDetector.toLabel(lang),
    );

    var prior = conversationHistory
        .where(
          (m) =>
              !m.isTypingIndicator &&
              m.status == MessageStatus.sent &&
              !m.isSystem,
        )
        .toList();

    /// Evita duplicar el último mensaje del usuario
    if (prior.isNotEmpty &&
        prior.last.isUser &&
        prior.last.text.trim() == trimmed) {
      prior = prior.sublist(0, prior.length - 1);
    }

    /// Toma SOLO los últimos mensajes relevantes
    final limitedPrior = prior.length > ChatbotConfig.maxConversationHistory
        ? prior.sublist(
            prior.length - ChatbotConfig.maxConversationHistory,
          )
        : prior;

    final history = limitedPrior
        .map((m) => m.toGeminiPart())
        .toList();

    final request = GeminiRequest(
      systemPrompt: systemPrompt,
      conversationHistory: history,
      userMessage: trimmed,
      temperature: ChatbotConfig.temperature,
      maxTokens: ChatbotConfig.maxTokens,
    );

    /// Pequeño delay anti-spam para evitar rate limit
    await Future.delayed(const Duration(milliseconds: 800));

    return _makeApiCall(request);
  }

  Future<GeminiResponse> _makeApiCall(GeminiRequest request) async {
    final url = Uri.parse(
      '${ChatbotConfig.geminiBaseUrl}/${ChatbotConfig.geminiModel}:generateContent'
      '?key=${ChatbotConfig.geminiApiKey}',
    );

    try {
      final response = await _client
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode(request.toJson()),
          )
          .timeout(ChatbotConfig.requestTimeout);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return GeminiResponse.fromJson(json);
      }

      if (response.statusCode == 429) {
        return GeminiResponse.error('rate_limit');
      }

      if (response.statusCode == 401 ||
          response.statusCode == 403) {
        return GeminiResponse.error('auth');
      }

      return GeminiResponse.error(
        'http_${response.statusCode}',
      );
    } on TimeoutException {
      return GeminiResponse.error('timeout');
    } catch (e) {
      return GeminiResponse.error('network: $e');
    }
  }
}