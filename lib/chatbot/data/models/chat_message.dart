import 'package:uuid/uuid.dart';

enum MessageSender { user, bot, system }

enum MessageStatus { sending, sent, error }

class ChatMessage {
  ChatMessage({
    String? id,
    required this.text,
    required this.sender,
    DateTime? timestamp,
    this.status = MessageStatus.sent,
    this.isTypingIndicator = false,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final MessageStatus status;
  final bool isTypingIndicator;

  bool get isUser => sender == MessageSender.user;
  bool get isBot => sender == MessageSender.bot;
  bool get isSystem => sender == MessageSender.system;

  ChatMessage copyWith({
    String? text,
    MessageSender? sender,
    MessageStatus? status,
    bool? isTypingIndicator,
  }) {
    return ChatMessage(
      id: id,
      text: text ?? this.text,
      sender: sender ?? this.sender,
      timestamp: timestamp,
      status: status ?? this.status,
      isTypingIndicator: isTypingIndicator ?? this.isTypingIndicator,
    );
  }

  Map<String, dynamic> toGeminiPart() {
    return {
      'role': isUser ? 'user' : 'model',
      'parts': [
        {'text': text},
      ],
    };
  }
}
