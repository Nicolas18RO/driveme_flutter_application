/// Base de conocimiento estructurada para el chatbot DriveMe.
/// Se inyecta como contexto adicional en el prompt cuando aplica.
class DriveMeKnowledgeBase {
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

  static String getRelevantContext(String userMessage) {
    final lower = userMessage.toLowerCase();

    if (lower.contains('taxi') ||
        lower.contains('solicitar') ||
        lower.contains('request')) {
      return 'CONTEXT: User is asking about the taxi request process.';
    }
    if (lower.contains('segur') ||
        lower.contains('safe') ||
        lower.contains('protect')) {
      return 'CONTEXT: User is asking about safety and user protection features.';
    }
    if (lower.contains('tecnolog') ||
        lower.contains('technolog') ||
        lower.contains('flutter')) {
      return 'CONTEXT: User is asking about DriveMe\'s technology stack.';
    }
    if (lower.contains('chatbot') ||
        lower.contains('ia') ||
        lower.contains('ai') ||
        lower.contains('aria')) {
      return 'CONTEXT: User is asking about the AI chatbot itself.';
    }
    if (lower.contains('viaj') ||
        lower.contains('trip') ||
        lower.contains('histor')) {
      return 'CONTEXT: User is asking about trip history and tracking.';
    }
    return '';
  }
}
