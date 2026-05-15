import 'package:flutter/material.dart';

import 'package:drive_me_application_v02/chatbot/utils/chat_constants.dart';

class ChatbotHeader extends StatelessWidget {
  const ChatbotHeader({
    super.key,
    required this.isSpanish,
    required this.onClose,
    required this.onClear,
  });

  final bool isSpanish;
  final VoidCallback onClose;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [ChatColors.primaryBlue, ChatColors.primaryGreen],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.smart_toy_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  ChatStrings.botName,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  isSpanish
                      ? ChatStrings.botSubtitleEs
                      : ChatStrings.botSubtitleEn,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFF69F0AE),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: onClear,
            icon: const Icon(Icons.refresh_rounded,
                color: Colors.white70, size: 20),
            tooltip: isSpanish ? 'Nueva conversación' : 'New conversation',
          ),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded,
                color: Colors.white, size: 22),
            tooltip: isSpanish ? 'Cerrar' : 'Close',
          ),
        ],
      ),
    );
  }
}
