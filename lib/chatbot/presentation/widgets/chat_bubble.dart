import 'package:flutter/material.dart';

import 'package:drive_me_application_v02/chatbot/data/models/chat_message.dart';
import 'package:drive_me_application_v02/chatbot/utils/chat_constants.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:intl/intl.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) _buildBotAvatar(),
          if (!isUser) const SizedBox(width: 8),

          Flexible(
            child: Column(
              crossAxisAlignment: isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                _buildBubble(context),
                const SizedBox(height: 4),
                _buildTimestamp(context),
              ],
            ),
          ),

          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildBotAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            ChatColors.primaryBlue,
            ChatColors.primaryGreen,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: ChatColors.shadow,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          'A',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildBubble(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.88,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: ChatSpacing.bubblePaddingH,
        vertical: ChatSpacing.bubblePaddingV,
      ),
      decoration: BoxDecoration(
        color: message.isUser
            ? ChatColors.userBubble
            : ChatColors.botBubble,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(
            ChatSpacing.bubbleRadius,
          ),
          topRight: const Radius.circular(
            ChatSpacing.bubbleRadius,
          ),
          bottomLeft: Radius.circular(
            message.isUser
                ? ChatSpacing.bubbleRadius
                : 4,
          ),
          bottomRight: Radius.circular(
            message.isUser
                ? 4
                : ChatSpacing.bubbleRadius,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: ChatColors.shadow,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: message.isUser
          ? SelectableText(
              message.text,
              style: const TextStyle(
                color: ChatColors.userText,
                fontSize: 15,
                height: 1.5,
              ),
            )
          : MarkdownBody(
              data: message.text,
              selectable: true,
              shrinkWrap: true,
              softLineBreak: true,
              fitContent: true,
              styleSheet: MarkdownStyleSheet(
                p: const TextStyle(
                  color: ChatColors.botText,
                  fontSize: 15,
                  height: 1.5,
                ),
                listBullet: const TextStyle(
                  color: ChatColors.primaryBlue,
                ),
              ),
            ),
    );
  }

  Widget _buildTimestamp(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();

    final formatted = DateFormat(
      'HH:mm',
      locale,
    ).format(
      message.timestamp.toLocal(),
    );

    return Text(
      formatted,
      style: const TextStyle(
        color: ChatColors.timestampText,
        fontSize: 11,
      ),
    );
  }
}