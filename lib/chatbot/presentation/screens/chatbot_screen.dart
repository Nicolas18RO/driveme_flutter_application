import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:drive_me_application_v02/chatbot/data/services/language_detector.dart';
import 'package:drive_me_application_v02/chatbot/presentation/providers/chat_provider.dart';
import 'package:drive_me_application_v02/chatbot/presentation/widgets/chat_input_bar.dart';
import 'package:drive_me_application_v02/chatbot/presentation/widgets/chat_message_list.dart';
import 'package:drive_me_application_v02/chatbot/presentation/widgets/chatbot_header.dart';
import 'package:drive_me_application_v02/chatbot/utils/chat_constants.dart';

class ChatbotScreen extends ConsumerStatefulWidget {
  const ChatbotScreen({super.key});

  @override
  ConsumerState<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends ConsumerState<ChatbotScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  DetectedLanguage _currentLanguage = DetectedLanguage.spanish;
  bool _isInputEmpty = true;

  static const _faqEs = [
    '¿Qué es DriveMe?',
    '¿Cómo solicito un taxi?',
    '¿Cómo funciona la app?',
  ];

  static const _faqEn = [
    'What is DriveMe?',
    'How do I request a taxi?',
    'How does the app work?',
  ];

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onTextChanged(String text) {
    setState(() {
      _isInputEmpty = text.trim().isEmpty;
    });
    if (text.isNotEmpty) {
      final detected = LanguageDetector.detect(text);
      if (detected != DetectedLanguage.unknown) {
        setState(() => _currentLanguage = detected);
        ref.read(detectedLanguageProvider.notifier).state = detected;
      }
    }
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final chatState = ref.read(chatProvider);
    if (chatState.isLoading) return;

    _textController.clear();
    setState(() => _isInputEmpty = true);

    await ref.read(chatProvider.notifier).sendMessage(text, _currentLanguage);

    if (!mounted) return;
    _scrollToBottom();
  }

  Future<void> _sendPreset(String text, DetectedLanguage lang) async {
    setState(() => _currentLanguage = lang);
    ref.read(detectedLanguageProvider.notifier).state = lang;
    final chatState = ref.read(chatProvider);
    if (chatState.isLoading) return;
    await ref.read(chatProvider.notifier).sendMessage(text, lang);
    if (!mounted) return;
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final isSpanish = _currentLanguage == DetectedLanguage.spanish;

    ref.listen<ChatState>(chatProvider, (previous, next) {
      if (previous == null) return;
      final lenChanged = previous.messages.length != next.messages.length;
      final replyArrived = previous.isLoading && !next.isLoading;
      if (lenChanged || replyArrived) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: ChatColors.chatBackground,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ChatbotHeader(
                      isSpanish: isSpanish,
                      onClose: () => Navigator.of(context).pop(),
                      onClear: () {
                        ref.read(chatProvider.notifier).clearChat();
                        setState(() {
                          _currentLanguage = DetectedLanguage.spanish;
                        });
                        ref.read(detectedLanguageProvider.notifier).state =
                            DetectedLanguage.spanish;
                      },
                    ),
                    _buildFaqChips(isSpanish),
                    Expanded(
                      child: ChatMessageList(
                        messages: chatState.messages,
                        scrollController: _scrollController,
                      ),
                    ),
                    ChatInputBar(
                      controller: _textController,
                      onChanged: _onTextChanged,
                      onSend: _sendMessage,
                      isSpanish: isSpanish,
                      isEmpty: _isInputEmpty,
                      isLoading: chatState.isLoading,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqChips(bool isSpanish) {
    final items = isSpanish ? _faqEs : _faqEn;
    final lang = isSpanish ? DetectedLanguage.spanish : DetectedLanguage.english;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final q in items) ...[
              ActionChip(
                label: Text(q, style: const TextStyle(fontSize: 12)),
                onPressed: () => _sendPreset(q, lang),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }
}
