import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:drive_me_application_v02/chatbot/data/models/chat_message.dart';
import 'package:drive_me_application_v02/chatbot/data/models/gemini_request.dart';
import 'package:drive_me_application_v02/chatbot/data/services/gemini_service.dart';
import 'package:drive_me_application_v02/chatbot/data/services/language_detector.dart';
import 'package:drive_me_application_v02/chatbot/utils/chat_constants.dart';

final geminiServiceProvider = Provider<GeminiService>((ref) {
  final service = GeminiService();
  ref.onDispose(service.dispose);
  return service;
});

/// Expuesto para chips / UI que quieran leer el idioma detectado en el teclado.
final detectedLanguageProvider =
    StateProvider<DetectedLanguage>((ref) => DetectedLanguage.spanish);

class ChatState {
  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<ChatMessage> messages;
  final bool isLoading;
  final String? errorMessage;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier(this._ref) : super(const ChatState()) {
    _addWelcomeMessage();
  }

  final Ref _ref;
  int _requestId = 0;

  void _addWelcomeMessage() {
    final welcome = ChatMessage(
      text: ChatStrings.welcomeInitialEs,
      sender: MessageSender.system,
    );
    state = state.copyWith(messages: [welcome], clearError: true);
  }

  bool _isSpanish(DetectedLanguage lang) {
    if (lang == DetectedLanguage.spanish) return true;
    if (lang == DetectedLanguage.english) return false;
    return true;
  }

  String _mapErrorToUserText(GeminiResponse response, DetectedLanguage lang) {
    final es = _isSpanish(lang);
    final code = response.errorMessage ?? '';
    if (code == 'timeout') {
      return es ? ChatStrings.timeoutEs : ChatStrings.timeoutEn;
    }
    if (code == 'auth') {
      return es ? ChatStrings.authEs : ChatStrings.authEn;
    }
    if (code == 'API not configured') {
      return es ? ChatStrings.noKeyEs : ChatStrings.noKeyEn;
    }
    if (code == 'Message too long') {
      return es ? ChatStrings.messageTooLongEs : ChatStrings.messageTooLongEn;
    }
    if (code == 'Empty message') {
      return es ? 'Escribe un mensaje breve.' : 'Please write a short message.';
    }
    if (code == 'service_unavailable') {
      return es
          ? ChatStrings.serviceUnavailableEs
          : ChatStrings.serviceUnavailableEn;
    }
    return es ? ChatStrings.errorEs : ChatStrings.errorEn;
  }

  Future<void> sendMessage(String userText, DetectedLanguage lang) async {
    if (userText.trim().isEmpty) return;

    final requestId = ++_requestId;
    final trimmed = userText.trim();

    final userMessage = ChatMessage(
      text: trimmed,
      sender: MessageSender.user,
    );

    final typingIndicator = ChatMessage(
      text: '...',
      sender: MessageSender.bot,
      isTypingIndicator: true,
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage, typingIndicator],
      isLoading: true,
      clearError: true,
    );

    final gemini = _ref.read(geminiServiceProvider);
    final response = await gemini.sendMessage(
      userMessage: trimmed,
      conversationHistory: state.messages
          .where((m) => !m.isTypingIndicator)
          .toList(),
      detectedLanguage: lang,
    );

    if (requestId != _requestId) return;

    final withoutTyping =
        state.messages.where((m) => !m.isTypingIndicator).toList();

    if (response.isError) {
      final errorText = _mapErrorToUserText(response, lang);
      final botMessage = ChatMessage(
        text: errorText,
        sender: MessageSender.bot,
        status: MessageStatus.error,
      );
      state = state.copyWith(
        messages: [...withoutTyping, botMessage],
        isLoading: false,
        errorMessage: response.errorMessage,
      );
      return;
    }

    final botResponse = ChatMessage(
      text: response.text.trim(),
      sender: MessageSender.bot,
    );

    state = state.copyWith(
      messages: [...withoutTyping, botResponse],
      isLoading: false,
    );
  }

  void clearChat() {
    _requestId++;
    state = const ChatState();
    _addWelcomeMessage();
  }
}

final chatProvider =
    StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref);
});
