import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:drive_me_application_v02/chatbot/config/chatbot_config.dart';
import 'package:drive_me_application_v02/chatbot/data/models/chat_message.dart';
import 'package:drive_me_application_v02/chatbot/data/models/gemini_request.dart';
import 'package:drive_me_application_v02/chatbot/data/services/language_detector.dart';
import 'package:drive_me_application_v02/chatbot/domain/prompts/system_prompt.dart';
import 'package:drive_me_application_v02/chatbot/knowledge/driveme_knowledge_base.dart';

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

    if (trimmed.length > 300) {
      return GeminiResponse.error('Message too long');
    }

    final lang = detectedLanguage ?? LanguageDetector.detect(trimmed);
    final isSpanish = lang != DetectedLanguage.english;

    final grounding =
        DriveMeKnowledgeBase.groundingForModel(trimmed, isSpanish);

    final systemPrompt = DriveMeSystemPrompt.build(
      detectedLanguage: LanguageDetector.toLabel(lang),
      grounding: grounding,
    );

    var prior = conversationHistory
        .where(
          (m) =>
              !m.isTypingIndicator &&
              m.status == MessageStatus.sent &&
              !m.isSystem,
        )
        .toList();

    if (prior.isNotEmpty &&
        prior.last.isUser &&
        prior.last.text.trim() == trimmed) {
      prior = prior.sublist(0, prior.length - 1);
    }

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

    return _makeApiCallWithRetries(
      request,
      isSpanish: isSpanish,
      userMessage: trimmed,
    );
  }

  /// Reintenta ante 429 / timeout / errores de red para evitar cortes en demo.
  /// Si sigue fallando, devuelve un texto corto útil (no "demasiadas solicitudes").
  Future<GeminiResponse> _makeApiCallWithRetries(
    GeminiRequest request, {
    required bool isSpanish,
    required String userMessage,
  }) async {
    final url = Uri.parse(
      '${ChatbotConfig.geminiBaseUrl}/${ChatbotConfig.geminiModel}:generateContent'
      '?key=${ChatbotConfig.geminiApiKey}',
    );

    const maxAttempts = 4;
    var lastRetriable = false;

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (attempt > 0) {
        await Future.delayed(Duration(milliseconds: 450 * attempt));
      }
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
          final parsed = GeminiResponse.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>,
          );
          if (!parsed.isError) {
            return parsed;
          }
          // Respuesta 200 pero sin texto (p. ej. bloqueo): no reintentar en bucle infinito
          return parsed;
        }

        if (response.statusCode == 429) {
          lastRetriable = true;
          continue;
        }

        if (response.statusCode == 401 || response.statusCode == 403) {
          return GeminiResponse.error('auth');
        }

        if (response.statusCode >= 500 && response.statusCode < 600) {
          lastRetriable = true;
          continue;
        }

        return GeminiResponse.error('http_${response.statusCode}');
      } on TimeoutException {
        lastRetriable = true;
        continue;
      } catch (_) {
        lastRetriable = true;
        continue;
      }
    }

    if (lastRetriable) {
      final offline = DriveMeKnowledgeBase.offlineReplyIfAvailable(
        userMessage,
        isSpanish,
      );
      if (offline != null) {
        return GeminiResponse(text: offline);
      }
      return GeminiResponse.error('service_unavailable');
    }

    return GeminiResponse.error('timeout');
  }
}
