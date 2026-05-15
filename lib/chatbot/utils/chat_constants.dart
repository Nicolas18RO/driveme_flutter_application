import 'package:flutter/material.dart';

class ChatColors {
  static const Color primaryBlue = Color(0xFF1565C0);
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color accentBlue = Color(0xFF42A5F5);
  static const Color accentGreen = Color(0xFF66BB6A);

  static const Color chatBackground = Color(0xFFF5F7FA);
  static const Color userBubble = Color(0xFF1565C0);
  static const Color botBubble = Color(0xFFFFFFFF);
  static const Color inputBackground = Color(0xFFFFFFFF);

  static const Color userText = Color(0xFFFFFFFF);
  static const Color botText = Color(0xFF1A1A2E);
  static const Color subtitleText = Color(0xFF757575);
  static const Color timestampText = Color(0xFF9E9E9E);

  static const Color fabGradientStart = Color(0xFF1565C0);
  static const Color fabGradientEnd = Color(0xFF2E7D32);
  static const Color divider = Color(0xFFE0E0E0);
  static const Color shadow = Color(0x1A000000);
}

class ChatSpacing {
  static const double bubblePaddingH = 16.0;
  static const double bubblePaddingV = 12.0;
  static const double messagePaddingH = 16.0;
  static const double messagePaddingV = 6.0;
  static const double bubbleRadius = 20.0;
  static const double inputHeight = 56.0;
  static const double fabSize = 60.0;
}

class ChatStrings {
  static const String botName = 'ARIA';
  static const String botSubtitleEn = 'DriveMe AI Assistant';
  static const String botSubtitleEs = 'Asistente IA de DriveMe';

  static const String inputHintEn = 'Ask me about DriveMe...';
  static const String inputHintEs = 'Pregúntame sobre DriveMe...';

  /// Mensaje de bienvenida fijo (español), primera experiencia en la app.
  static const String welcomeInitialEs = '👋 Bienvenido a DriveMe AI.\n'
      'Soy tu asistente inteligente especializado en movilidad, innovación y desarrollo humano.\n\n'
      'Recuerda:\n'
      '\'Soy LIBRE, AUTÓNOMO Y RESPONSABLE a través del diálogo y la construcción.\'\n\n'
      '¿Cómo puedo ayudarte hoy?';

  static const String errorEn =
      'Sorry, I can\'t respond right now. Please try again in a few seconds.';
  static const String errorEs =
      'Lo siento, en este momento no puedo responder. Intenta nuevamente en unos segundos.';

  static const String timeoutEn =
      'The request took too long. Please check your connection and try again.';
  static const String timeoutEs =
      'La solicitud tardó demasiado. Verifica tu conexión e intenta de nuevo.';

  static const String noKeyEn =
      'The chatbot is not configured yet. Add your Gemini API key in assets/chatbot.env.';
  static const String noKeyEs =
      'El chatbot no está configurado aún. Añade tu clave de Gemini en assets/chatbot.env.';

  static const String rateLimitEn =
      'Too many requests. Please wait a moment and try again.';
  static const String rateLimitEs =
      'Demasiadas solicitudes. Espera un momento e intenta de nuevo.';
}
