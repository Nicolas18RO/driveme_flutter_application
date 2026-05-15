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
      'Something went wrong. Check your internet or try again in a moment.';
  static const String errorEs =
      'Algo salió mal. Revisa tu internet o vuelve a intentar en un momento.';

  static const String timeoutEn =
      'The connection is slow. Check Wi‑Fi or mobile data and try again.';
  static const String timeoutEs =
      'La conexión va lenta. Revisa Wi‑Fi o datos móviles e inténtalo otra vez.';

  static const String noKeyEn =
      'Chat needs setup: add your Gemini key in assets/chatbot.env (see README).';
  static const String noKeyEs =
      'El chat necesita configuración: pon tu clave de Gemini en assets/chatbot.env (ver README).';

  static const String authEn =
      'The API key was rejected. Check it in assets/chatbot.env and try again.';
  static const String authEs =
      'La clave de la API no es válida. Revísala en assets/chatbot.env e inténtalo de nuevo.';

  static const String messageTooLongEn =
      'Please use a shorter message (max ~300 characters).';
  static const String messageTooLongEs =
      'Usa un mensaje más corto (máx. ~300 caracteres).';

  static const String serviceUnavailableEn =
      'I could not reach the assistant right now. Wait a few seconds and send your question again.';
  static const String serviceUnavailableEs =
      'No pude conectar con el asistente en este momento. Espera unos segundos y vuelve a enviar tu pregunta.';
}
