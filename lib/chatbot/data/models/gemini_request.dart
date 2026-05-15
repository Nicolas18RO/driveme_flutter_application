class GeminiRequest {
  GeminiRequest({
    required this.systemPrompt,
    required this.conversationHistory,
    required this.userMessage,
    this.temperature = 0.1,
    this.maxTokens = 300,
  });

  final String systemPrompt;
  final List<Map<String, dynamic>> conversationHistory;
  final String userMessage;
  final double temperature;
  final int maxTokens;

  Map<String, dynamic> toJson() {
    return {
      'system_instruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': [
        ...conversationHistory,
        {
          'role': 'user',
          'parts': [
            {'text': userMessage},
          ],
        },
      ],
      'generationConfig': {
        'temperature': temperature,
        'maxOutputTokens': maxTokens,
        'topP': 0.8,
        'topK': 30,
      },
      'safetySettings': [
        {
          'category': 'HARM_CATEGORY_HARASSMENT',
          'threshold': 'BLOCK_MEDIUM_AND_ABOVE',
        },
        {
          'category': 'HARM_CATEGORY_HATE_SPEECH',
          'threshold': 'BLOCK_MEDIUM_AND_ABOVE',
        },
      ],
    };
  }
}

class GeminiResponse {
  GeminiResponse({
    required this.text,
    this.isError = false,
    this.errorMessage,
  });

  final String text;
  final bool isError;
  final String? errorMessage;

  factory GeminiResponse.fromJson(Map<String, dynamic> json) {
    try {
      final candidates = json['candidates'];
      if (candidates == null || candidates is! List || candidates.isEmpty) {
        final promptFeedback = json['promptFeedback'];
        return GeminiResponse(
          text: '',
          isError: true,
          errorMessage: 'no_candidates: $promptFeedback',
        );
      }
      final first = candidates.first;
      if (first is! Map<String, dynamic>) {
        return GeminiResponse(
          text: '',
          isError: true,
          errorMessage: 'invalid_candidate',
        );
      }
      final content = first['content'];
      if (content is! Map<String, dynamic>) {
        return GeminiResponse(
          text: '',
          isError: true,
          errorMessage: 'no_content',
        );
      }
      final parts = content['parts'];
      if (parts is! List || parts.isEmpty) {
        return GeminiResponse(
          text: '',
          isError: true,
          errorMessage: 'empty_parts',
        );
      }
      final part0 = parts.first;
      if (part0 is! Map<String, dynamic> || part0['text'] is! String) {
        return GeminiResponse(
          text: '',
          isError: true,
          errorMessage: 'no_text',
        );
      }
      final text = (part0['text'] as String).trim();
      if (text.isEmpty) {
        return GeminiResponse(
          text: '',
          isError: true,
          errorMessage: 'empty_text',
        );
      }
      return GeminiResponse(text: text);
    } catch (e) {
      return GeminiResponse(
        text: '',
        isError: true,
        errorMessage: 'parse_error: $e',
      );
    }
  }

  factory GeminiResponse.error(String message) {
    return GeminiResponse(text: '', isError: true, errorMessage: message);
  }
}
