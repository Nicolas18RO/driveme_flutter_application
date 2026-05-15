import 'package:flutter/material.dart';

import 'package:drive_me_application_v02/chatbot/data/models/chat_message.dart';
import 'package:drive_me_application_v02/chatbot/presentation/widgets/chat_bubble.dart';
import 'package:drive_me_application_v02/chatbot/presentation/widgets/typing_indicator.dart';

class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    required this.messages,
    required this.scrollController,
  });

  final List<ChatMessage> messages;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(
        vertical: 8,
        horizontal: 4,
      ),
      children: messages.map((message) {
        if (message.isTypingIndicator) {
          return const TypingIndicator();
        }

        if (message.isSystem) {
          return ChatBubble(
            message: message.copyWith(
              sender: MessageSender.bot,
            ),
          );
        }

        return ChatBubble(message: message);
      }).toList(),
    );
  }
}