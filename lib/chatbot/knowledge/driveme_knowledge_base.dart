/// Base de conocimiento para ARIA: hechos verificables y respuestas offline por tema.
class DriveMeKnowledgeBase {
  DriveMeKnowledgeBase._();

  static const Map<String, String> spanishFAQs = {
    '¿qué es driveme?':
        'DriveMe es una plataforma de movilidad urbana inteligente que conecta a usuarios '
        'con conductores de confianza a través de una aplicación móvil moderna. Ofrece '
        'solicitud de taxis en tiempo real, seguimiento GPS del viaje, historial de viajes '
        'y soporte mediante inteligencia artificial.',

    '¿cómo solicito un taxi?':
        'Para solicitar un taxi en DriveMe:\n'
        '• Abre la app y asegúrate de tener la ubicación activada\n'
        '• Tu posición actual aparecerá automáticamente en el mapa\n'
        '• Ingresa tu destino en el campo de búsqueda (cuando esté disponible)\n'
        '• Selecciona el tipo de servicio que prefieras\n'
        '• Confirma tu solicitud y espera la asignación de un conductor\n'
        '• Sigue el viaje en tiempo real desde la pantalla principal',

    '¿cómo funciona la app?':
        'DriveMe funciona conectando tu dispositivo con nuestra red de conductores verificados '
        'mediante tecnología GPS y algoritmos de asignación inteligente. La app usa Flutter '
        'para una experiencia fluida, Firebase para autenticación y datos, y Gemini AI para '
        'soporte inteligente como el que estás recibiendo ahora.',

    '¿cómo veo mis viajes?':
        'Puedes ver tu historial de viajes en la sección "Mis Viajes" del menú principal cuando '
        'esté habilitada en tu versión. Ahí encontrarás detalles de cada viaje: fecha, ruta, '
        'conductor, duración y costo.',

    '¿qué tecnologías usa driveme?':
        'DriveMe está construido con:\n'
        '• Flutter y Dart para la interfaz móvil multiplataforma\n'
        '• Firebase para autenticación y datos\n'
        '• Mapas (por ejemplo Mapbox/flutter_map) para ubicación y mapa\n'
        '• Gemini AI (Google) para el asistente inteligente\n'
        '• APIs REST para comunicación con el backend\n'
        '• Arquitectura modular para mantenibilidad',

    '¿cómo funciona el chatbot?':
        'Soy ARIA, el asistente de inteligencia artificial de DriveMe. Utilizo la API de '
        'Gemini de Google para procesar tus preguntas y generar respuestas contextuales '
        'sobre DriveMe. Detecto si escribes en español o inglés y respondo en el mismo idioma. '
        'Mi conocimiento está enfocado en DriveMe y movilidad.',

    '¿cómo protege driveme al usuario?':
        'DriveMe prioriza tu seguridad con:\n'
        '• Verificación de identidad de conductores (según despliegue)\n'
        '• Seguimiento GPS en tiempo real\n'
        '• Sistema de calificación\n'
        '• Buenas prácticas de privacidad y datos\n'
        '• Uso consciente de la tecnología alineado con el bienestar humano',
  };

  static const Map<String, String> englishFAQs = {
    'what is driveme?':
        'DriveMe is an intelligent urban mobility platform that connects users with trusted '
        'drivers through a modern mobile application. It offers real-time taxi requests, '
        'GPS trip tracking, trip history, and AI-powered support.',

    'how do i request a taxi?':
        'To request a taxi on DriveMe:\n'
        '• Open the app and make sure location is enabled\n'
        '• Your current position appears automatically on the map\n'
        '• Enter your destination in the search field (when available)\n'
        '• Select your preferred service type\n'
        '• Confirm your request and wait for a driver to be assigned\n'
        '• Track the trip in real-time from the main screen',

    'how does the app work?':
        'DriveMe works by connecting your device with our network of verified drivers '
        'using GPS technology and intelligent assignment algorithms. The app uses Flutter '
        'for a smooth cross-platform experience, Firebase for authentication and data, and '
        'Gemini AI for intelligent support.',

    'how can i view my trips?':
        'You can view your trip history in the "My Trips" section of the main menu when '
        'enabled in your build. There you\'ll find details for each trip.',

    'what technologies does driveme use?':
        'DriveMe is built with:\n'
        '• Flutter and Dart for cross-platform mobile UI\n'
        '• Firebase for authentication and data\n'
        '• Maps (e.g. Mapbox/flutter_map) for location\n'
        '• Gemini AI (Google) for the intelligent assistant\n'
        '• REST APIs for backend communication\n'
        '• Modular architecture for maintainability',

    'how does the chatbot work?':
        'I am ARIA, DriveMe\'s artificial intelligence assistant. I use Google\'s Gemini API '
        'to process your questions and generate contextual responses about DriveMe. I detect '
        'Spanish or English and respond in the same language.',

    'how does driveme protect users?':
        'DriveMe prioritizes your safety with:\n'
        '• Driver verification (depending on rollout)\n'
        '• Real-time GPS tracking\n'
        '• Rating system\n'
        '• Privacy-conscious design\n'
        '• Technology used to support human wellbeing',
  };

  /// Texto de referencia para el modelo (compacto).
  static const String _transhumanGroundingEs =
      'Declaración de persona transhumana (marco que inspira a DriveMe/ARIA, difundido en '
      'ámbito académico colombiano, p. ej. Universidad de Cundinamarca): la persona como '
      'sujeto libre, autónomo y responsable en diálogo con la ciencia y la tecnología; énfasis '
      'en dignidad humana, bienestar, equilibrio emocional y social, innovación ética y '
      'comunidad en armonía. No es “transhumanismo” de ciencia ficción; es reflexión ética '
      'sobre tecnología al servicio de las personas.';

  static const String _transhumanGroundingEn =
      'Transhuman person declaration (framework inspiring DriveMe/ARIA, promoted in Colombian '
      'academic circles, e.g. University of Cundinamarca): the person as free, autonomous and '
      'responsible in dialogue with science and technology; emphasis on human dignity, '
      'wellbeing, emotional and social balance, ethical innovation and harmonious community. '
      'It is not sci‑fi transhumanism; it is ethical reflection on technology serving people.';

  /// Respuesta offline completa (si la API no está disponible).
  static const String transhumanAnswerEs =
      'La **declaración de persona transhumana**, en la línea que DriveMe toma como referencia '
      '(difusión académica vinculada a la Universidad de Cundinamarca), habla de la persona '
      'como **libre, autónoma y responsable** en el uso consciente de la ciencia y la tecnología: '
      'no se trata de “dejar de ser humano”, sino de **perfeccionarse con ética**, cuidando la '
      'dignidad, el bienestar emocional y social, la innovación responsable y la vida en comunidad '
      'en paz y armonía. En DriveMe ese marco orienta el mensaje de movilidad consciente: '
      'tecnología útil, respetuosa y al servicio de las personas.';

  static const String transhumanAnswerEn =
      'The **transhuman person declaration**, in the sense DriveMe references (academic outreach '
      'linked to the University of Cundinamarca), describes the person as **free, autonomous and '
      'responsible** in the conscious use of science and technology: not about “stopping being '
      'human”, but about **developing with ethics**, protecting dignity, emotional and social '
      'wellbeing, responsible innovation and peaceful community life. In DriveMe that framework '
      'guides conscious mobility: technology that is useful, respectful and people‑centered.';

  static bool _isTranshumanTopic(String q) {
    if (q.contains('transhuman') ||
        q.contains('transhumano') ||
        q.contains('transhumana') ||
        q.contains('transhumanism')) {
      return true;
    }
    if (q.contains('cundinamarca') || q.contains('ucundinamarca')) {
      return true;
    }
    if (q.contains('persona trans')) {
      return true;
    }
    if ((q.contains('declaración') || q.contains('declaracion')) &&
        (q.contains('trans') ||
            q.contains('persona') ||
            q.contains('humana') ||
            q.contains('humano'))) {
      return true;
    }
    if (q.contains('libre') &&
        (q.contains('autónom') || q.contains('autonom')) &&
        (q.contains('responsable') ||
            q.contains('dialogo') ||
            q.contains('diálogo'))) {
      return true;
    }
    if (q.contains('free') &&
        q.contains('autonom') &&
        q.contains('responsible') &&
        q.contains('dialogue')) {
      return true;
    }
    return false;
  }

  static bool _isAppHowToTopic(String q) {
    return q.contains('taxi') ||
        q.contains('solicit') ||
        q.contains('pedir') ||
        q.contains('viaje') ||
        q.contains('mapa') ||
        q.contains('ubicacion') ||
        q.contains('ubicación') ||
        q.contains('request') ||
        q.contains('ride') ||
        q.contains('trip') ||
        q.contains('map') ||
        q.contains('account') ||
        q.contains('cuenta') ||
        q.contains('login') ||
        q.contains('registr');
  }

  /// Hechos que el modelo debe integrar (reduce respuestas genéricas erróneas).
  static String groundingForModel(String userMessage, bool isSpanish) {
    final q = userMessage.toLowerCase();
    final parts = <String>[];

    if (_isTranshumanTopic(q)) {
      parts.add(isSpanish ? _transhumanGroundingEs : _transhumanGroundingEn);
    }
    if (_isAppHowToTopic(q)) {
      parts.add(
        isSpanish
            ? 'DriveMe: app Flutter con mapa y GPS; el usuario solicita el servicio desde la '
                'pantalla principal confirmando ubicación y destino según la versión.'
            : 'DriveMe: Flutter app with map and GPS; the user requests a ride from the main '
                'screen by confirming location and destination depending on the build.',
      );
    }

    return parts.join('\n\n');
  }

  /// Respuesta local si Gemini no responde (solo temas que controlamos con texto fijo).
  static String? offlineReplyIfAvailable(String userMessage, bool isSpanish) {
    final q = userMessage.toLowerCase().trim();

    if (_isTranshumanTopic(q)) {
      return isSpanish ? transhumanAnswerEs : transhumanAnswerEn;
    }

    final faqs = isSpanish ? spanishFAQs : englishFAQs;
    for (final entry in faqs.entries) {
      final key = entry.key;
      final keywords = key
          .replaceAll('?', '')
          .replaceAll('¿', '')
          .split(' ')
          .where((w) => w.length > 3)
          .toList();
      final hit = keywords.isNotEmpty && keywords.every((w) => q.contains(w));
      if (hit) {
        return entry.value;
      }
    }

    if (q.contains('driveme') &&
        (q.contains('qué') || q.contains('que ') || q.contains('what'))) {
      return isSpanish
          ? spanishFAQs['¿qué es driveme?']!
          : englishFAQs['what is driveme?']!;
    }

    return null;
  }

  @Deprecated('Usar groundingForModel u offlineReplyIfAvailable.')
  static String getRelevantContext(String userMessage) {
    final g = groundingForModel(userMessage, true);
    return g.isEmpty ? '' : 'CONTEXT:\n$g';
  }
}
