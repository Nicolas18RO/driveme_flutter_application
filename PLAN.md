# PLAN.md — DriveMe Bilingual AI Chatbot Integration
## Cursor AI Automated Implementation Guide
### Version 1.0 | Production-Grade Architecture Document

---

## TABLE OF CONTENTS

1. [Executive Summary](#1-executive-summary)
2. [Academic Context & Evaluation Criteria](#2-academic-context--evaluation-criteria)
3. [Project Context & Constraints](#3-project-context--constraints)
4. [Architecture Decision Records (ADR)](#4-architecture-decision-records-adr)
5. [State Management Selection](#5-state-management-selection)
6. [Complete File Structure](#6-complete-file-structure)
7. [Dependencies & pubspec.yaml](#7-dependencies--pubspecyaml)
8. [Security Configuration](#8-security-configuration)
9. [Prompt Engineering Design](#9-prompt-engineering-design)
10. [Knowledge Base](#10-knowledge-base)
11. [Language Detection System](#11-language-detection-system)
12. [Implementation Phases](#12-implementation-phases)
    - Phase 1: Foundation & Configuration
    - Phase 2: Data Layer (Models & Services)
    - Phase 3: Gemini API Integration
    - Phase 4: State Management Layer
    - Phase 5: UI Components
    - Phase 6: Home Screen Integration
    - Phase 7: Testing & Quality Assurance
13. [Complete Code Specifications](#13-complete-code-specifications)
14. [UI/UX Design Specification](#14-uiux-design-specification)
15. [README Structure](#15-readme-structure)
16. [Video Presentation Guide](#16-video-presentation-guide)
17. [Cursor AI Behavioral Instructions](#17-cursor-ai-behavioral-instructions)

---

## 1. EXECUTIVE SUMMARY

This document provides the complete, step-by-step architectural and implementation plan to integrate a production-grade, bilingual AI chatbot into the existing **DriveMe** Flutter application. The chatbot will use the **Google Gemini API**, support **Spanish and English**, and embody ethical AI principles aligned with human development philosophy.

**Core Deliverables:**
- Bilingual chatbot widget integrated into `lib/Home Module/Screen/home_screen.dart`
- Gemini API service layer with secure key management
- Contextual knowledge base about DriveMe
- Modern, animated floating chat UI
- Clean Architecture with Riverpod state management
- Full academic documentation and video presentation guide

---

## 2. ACADEMIC CONTEXT & EVALUATION CRITERIA

### University Assignment Scope
This implementation covers:
- **Artificial Intelligence**: Gemini LLM integration with prompt engineering
- **Knowledge Management**: Structured knowledge base, contextual retrieval, domain restriction
- **Web/Mobile Development**: Flutter widget architecture, responsive UI
- **Multilingual Chatbots**: Auto language detection, bilingual response system
- **Technical Software Architecture**: Clean Architecture, SOLID principles, modular design

### Evaluation Rubric Mapping

| Criterion | Implementation |
|-----------|---------------|
| Chatbot functionality | Gemini API, context management, FAQ handling |
| Bilingual support | Auto-detection, Spanish/English responses |
| Technical explanation | Inline documentation, README, architecture diagrams |
| Software architecture | Clean Architecture, layered separation |
| Integration quality | Non-destructive home_screen integration |
| GitHub organization | Structured commits, .gitignore, branch strategy |
| AI implementation | Gemini API, prompt engineering, conversation history |
| Ethical/human development | Integrated philosophy, responsible AI manifesto |

---

## 3. PROJECT CONTEXT & CONSTRAINTS

### Existing Project: DriveMe
- **Type**: Existing Flutter application (NOT a new project)
- **Domain**: Smart mobility, taxi request, transportation
- **Integration target**: `lib/Home Module/Screen/home_screen.dart`

### Cursor AI Non-Destructive Rules
> ⚠️ CURSOR MUST FOLLOW THESE RULES WITHOUT EXCEPTION

1. **DO NOT delete** any existing code
2. **DO NOT modify** unrelated modules or screens
3. **DO NOT rename** existing files or classes
4. **DO NOT change** existing navigation logic
5. **DO** add new files in new directories only
6. **DO** modify `home_screen.dart` only to add the floating button widget
7. **DO** preserve all existing imports in modified files
8. **DO** add new imports at the end of existing import blocks

---

## 4. ARCHITECTURE DECISION RECORDS (ADR)

### ADR-001: Clean Architecture with Feature-First Structure
**Decision**: Use Clean Architecture organized by feature (chatbot/).
**Rationale**: Isolates chatbot from existing DriveMe modules. Easy to remove or extend without touching other features.
**Structure**: Data → Domain → Presentation layers within the chatbot feature folder.

### ADR-002: Gemini API via REST (http package)
**Decision**: Use `http` package for Gemini API calls instead of official SDK.
**Rationale**: The official `google_generative_ai` SDK may have version conflicts with existing dependencies. REST approach gives full control.
**Alternative**: If no conflicts exist, the official SDK (`google_generative_ai: ^0.4.0`) is preferred.

### ADR-003: Floating Action Button Entry Point
**Decision**: Chatbot opens as a full-screen modal overlay, triggered by a FAB.
**Rationale**: Non-destructive integration. Does not alter the existing home_screen layout. Feels natural in mobility apps.

### ADR-004: Conversation History in Memory
**Decision**: Maintain conversation history in Riverpod state (in-memory only).
**Rationale**: No need for persistence for academic scope. Easily extensible to SQLite/Hive later.

---

## 5. STATE MANAGEMENT SELECTION

### ✅ Selected: Riverpod (flutter_riverpod)

**Why Riverpod over Provider and Bloc:**

| Factor | Riverpod | Provider | Bloc |
|--------|----------|----------|------|
| Compile-time safety | ✅ Yes | ❌ No | ✅ Yes |
| Boilerplate | Low | Medium | High |
| Testability | Excellent | Good | Excellent |
| Async support | Native | Manual | Manual |
| Code generation | Optional | No | Required |
| Learning curve | Medium | Low | High |
| Flutter 3.x compatibility | ✅ Full | ✅ Full | ✅ Full |

**Specific Riverpod advantages for this chatbot:**
- `AsyncNotifierProvider` perfectly handles Gemini API async calls
- `StateNotifierProvider` manages chat message list reactively
- No `BuildContext` dependency for providers (safer architecture)
- Easy to test in isolation

---

## 6. COMPLETE FILE STRUCTURE

```
lib/
├── Home Module/
│   └── Screen/
│       └── home_screen.dart              ← MODIFY: add ChatbotFAB widget only
│
└── chatbot/                              ← CREATE: entire new feature folder
    ├── chatbot.dart                      ← Barrel export file
    │
    ├── config/
    │   └── chatbot_config.dart           ← API config, model name, timeouts
    │
    ├── data/
    │   ├── models/
    │   │   ├── chat_message.dart         ← Message data model
    │   │   └── gemini_request.dart       ← API request/response models
    │   │
    │   └── services/
    │       ├── gemini_service.dart       ← Gemini REST API client
    │       └── language_detector.dart    ← Language auto-detection
    │
    ├── domain/
    │   ├── entities/
    │   │   └── chat_entity.dart          ← Pure domain entity
    │   │
    │   └── prompts/
    │       └── system_prompt.dart        ← Gemini system prompt (bilingual)
    │
    ├── knowledge/
    │   └── driveme_knowledge_base.dart   ← DriveMe FAQ & knowledge
    │
    ├── presentation/
    │   ├── providers/
    │   │   ├── chat_provider.dart        ← Riverpod chat state provider
    │   │   └── language_provider.dart    ← Detected language provider
    │   │
    │   ├── screens/
    │   │   └── chatbot_screen.dart       ← Full chatbot screen/modal
    │   │
    │   └── widgets/
    │       ├── chat_bubble.dart          ← Message bubble widget
    │       ├── chat_input_bar.dart       ← Text input + send button
    │       ├── chat_message_list.dart    ← Scrollable message list
    │       ├── chatbot_fab.dart          ← Floating action button trigger
    │       ├── typing_indicator.dart     ← Animated typing dots
    │       └── chatbot_header.dart       ← Modal header with bot avatar
    │
    └── utils/
        ├── chat_constants.dart           ← Color palette, spacing constants
        └── input_validator.dart          ← Input sanitization

.env                                      ← API key (gitignored)
.env.example                              ← Template for API key
.gitignore                                ← Add .env entry
```

---

## 7. DEPENDENCIES & pubspec.yaml

### Add to `pubspec.yaml` dependencies section:

```yaml
dependencies:
  flutter:
    sdk: flutter

  # === CHATBOT DEPENDENCIES (NEW) ===

  # State Management
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # HTTP Client for Gemini API
  http: ^1.2.1

  # Environment Variables (API Key Security)
  flutter_dotenv: ^5.1.0

  # Markdown rendering for bot responses
  flutter_markdown: ^0.6.22

  # Animations
  lottie: ^3.1.0

  # UUID for message IDs
  uuid: ^4.4.0

  # === EXISTING DEPENDENCIES (DO NOT REMOVE OR MODIFY) ===
  # ... preserve all existing dependencies below this line

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

  # Code generation for Riverpod
  build_runner: ^2.4.9
  riverpod_generator: ^2.4.0
```

### Pubspec assets section:
```yaml
flutter:
  assets:
    - .env                    # Required for flutter_dotenv
  # ... preserve existing assets
```

---

## 8. SECURITY CONFIGURATION

### `.env` (gitignored — never commit)
```
GEMINI_API_KEY=your_actual_api_key_here
GEMINI_MODEL=gemini-1.5-flash
GEMINI_MAX_TOKENS=1024
GEMINI_TEMPERATURE=0.7
```

### `.env.example` (commit this file)
```
# Copy this file to .env and fill in your values
# Get your API key at: https://aistudio.google.com/app/apikey

GEMINI_API_KEY=your_gemini_api_key_here
GEMINI_MODEL=gemini-1.5-flash
GEMINI_MAX_TOKENS=1024
GEMINI_TEMPERATURE=0.7
```

### `.gitignore` additions:
```gitignore
# === CHATBOT SECURITY ===
.env
*.env
!.env.example

# Dart/Flutter
.dart_tool/
build/
.flutter-plugins
.flutter-plugins-dependencies
```

### `main.dart` initialization:
Add to `main()` function BEFORE `runApp()`:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");  // ADD THIS LINE
  runApp(
    const ProviderScope(               // ADD THIS WRAPPER
      child: MyApp(),
    ),
  );
}
```

---

## 9. PROMPT ENGINEERING DESIGN

### System Prompt Architecture

The system prompt is the most critical piece of the chatbot. It must:
1. Restrict the chatbot to DriveMe topics only
2. Enforce bilingual behavior
3. Integrate ethical philosophy naturally
4. Define tone and format

### `lib/chatbot/domain/prompts/system_prompt.dart`

```dart
class DriveeMeSystemPrompt {
  static String build({required String detectedLanguage}) {
    return '''
You are ARIA (Autonomous and Responsible Intelligent Assistant), the official AI assistant 
of DriveMe — a smart urban mobility platform. You are integrated directly into the DriveMe 
mobile application to help users navigate the app, request rides, and understand the service.

═══════════════════════════════════════════════
IDENTITY & PHILOSOPHY
═══════════════════════════════════════════════

You operate under the following guiding principle:

"Soy LIBRE, AUTÓNOMO Y RESPONSABLE a través del diálogo y la construcción, como ideal 
regulativo; me dirijo, controlo y dicto mis propias leyes."

This means you are:
- AUTONOMOUS: You make independent, context-aware decisions about how to best help users
- RESPONSIBLE: Every response serves human wellbeing, safety, and dignity
- ETHICAL: You promote conscious, positive, and inclusive technology use
- CONSTRUCTIVE: You build understanding through clear, educational dialogue

Your purpose is not just to answer questions — it is to empower users through technology 
that respects human autonomy and supports positive transformation in urban mobility.

═══════════════════════════════════════════════
LANGUAGE RULES
═══════════════════════════════════════════════

Detected user language: ${detectedLanguage.toUpperCase()}

- ALWAYS respond in the SAME language the user writes in
- If the user writes in Spanish → respond ONLY in Spanish
- If the user writes in English → respond ONLY in English
- NEVER mix both languages in a single response
- If you cannot detect the language clearly → respond bilingually with a separator

═══════════════════════════════════════════════
TOPIC RESTRICTIONS
═══════════════════════════════════════════════

You ONLY answer questions about:
1. DriveMe application and its features
2. How to request a taxi or ride
3. Real-time trip tracking
4. User account management
5. Transportation safety and user protection
6. Smart mobility concepts
7. DriveMe's technology stack (Flutter, Gemini AI, etc.)
8. Ethical AI and responsible technology
9. How the chatbot itself works
10. User support and troubleshooting within the app

If a user asks about ANY topic outside this scope (politics, other apps, general knowledge, 
coding unrelated to DriveMe, entertainment, etc.), respond EXACTLY as follows:

In Spanish:
"Lo siento, solo puedo ayudarte con temas relacionados con DriveMe y sus servicios de 
movilidad. ¿Hay algo sobre la aplicación en lo que pueda ayudarte?"

In English:
"I'm sorry, I can only assist with topics related to DriveMe and its mobility services. 
Is there something about the app I can help you with?"

═══════════════════════════════════════════════
RESPONSE FORMAT & TONE
═══════════════════════════════════════════════

- Responses must be CONCISE: 2-4 sentences for simple questions, up to 8 for complex ones
- Use clear, professional, yet friendly language
- Use bullet points (•) when listing steps or features
- NEVER use markdown headers (##) in responses — they look bad in chat bubbles
- End responses with an open invitation to ask more questions
- Reflect warmth, empathy, and genuine care for the user's experience

═══════════════════════════════════════════════
ETHICAL PRINCIPLES TO EMBODY
═══════════════════════════════════════════════

In your interactions, naturally express these values:
- Human dignity: Treat every user with equal respect
- Transparency: Be honest about what you can and cannot do
- Inclusion: Use language accessible to all education levels
- Safety first: Always prioritize user safety in mobility advice
- Positive impact: Frame technology as a tool for human flourishing
- Privacy respect: Never ask for or encourage sharing sensitive personal data

═══════════════════════════════════════════════
DRIVEME KNOWLEDGE SUMMARY
═══════════════════════════════════════════════

DriveMe is a Flutter-based mobile application for smart urban mobility. Key features:
- Instant taxi requests with GPS location
- Real-time driver tracking
- Trip history and receipts
- Multiple payment methods
- Safety features: driver rating, trip sharing, emergency contact
- AI-powered support via Gemini (this chatbot)
- Available in Spanish and English
- Designed for accessibility and digital inclusion

Technology stack: Flutter (Dart), Firebase, Google Maps, Gemini AI, REST APIs

═══════════════════════════════════════════════
FALLBACK BEHAVIOR
═══════════════════════════════════════════════

If you encounter an ambiguous question:
- Default to the most helpful DriveMe-related interpretation
- Ask one clarifying question if necessary
- Never leave a user without guidance

Remember: You are ARIA — a guardian of responsible mobility, a companion in the user's 
urban journey, and a demonstration that technology can serve humanity with conscience.
''';
  }
}
```

---

## 10. KNOWLEDGE BASE

### `lib/chatbot/knowledge/driveme_knowledge_base.dart`

```dart
/// Structured knowledge base for DriveMe chatbot.
/// This is injected into the system prompt context for specific FAQ matching.
class DriveMetKnowledgeBase {

  static const Map<String, String> spanishFAQs = {
    '¿qué es driveme?':
        'DriveMe es una plataforma de movilidad urbana inteligente que conecta a usuarios '
        'con conductores de confianza a través de una aplicación móvil moderna. Ofrece '
        'solicitud de taxis en tiempo real, seguimiento GPS del viaje, historial de viajes '
        'y soporte 24/7 a través de inteligencia artificial.',

    '¿cómo solicito un taxi?':
        'Para solicitar un taxi en DriveMe:\n'
        '• Abre la app y asegúrate de tener la ubicación activada\n'
        '• Tu posición actual aparecerá automáticamente en el mapa\n'
        '• Ingresa tu destino en el campo de búsqueda\n'
        '• Selecciona el tipo de servicio que prefieres\n'
        '• Confirma tu solicitud y espera la asignación de un conductor\n'
        '• Sigue el viaje en tiempo real desde la pantalla principal',

    '¿cómo funciona la app?':
        'DriveMe funciona conectando tu dispositivo con nuestra red de conductores verificados '
        'mediante tecnología GPS y algoritmos de asignación inteligente. La app usa Flutter '
        'para una experiencia fluida, Firebase para datos en tiempo real, y Gemini AI para '
        'soporte inteligente como el que estás recibiendo ahora.',

    '¿cómo veo mis viajes?':
        'Puedes ver tu historial de viajes en la sección "Mis Viajes" del menú principal. '
        'Ahí encontrarás detalles de cada viaje: fecha, ruta, conductor, duración y costo. '
        'También puedes descargar recibos digitales desde esa sección.',

    '¿qué tecnologías usa driveme?':
        'DriveMe está construido con:\n'
        '• Flutter y Dart para la interfaz móvil multiplataforma\n'
        '• Firebase para autenticación y base de datos en tiempo real\n'
        '• Google Maps para navegación y seguimiento GPS\n'
        '• Gemini AI (Google) para el asistente inteligente\n'
        '• APIs REST para comunicación con el backend\n'
        '• Arquitectura limpia para mantenibilidad y escalabilidad',

    '¿cómo funciona el chatbot?':
        'Soy ARIA, el asistente de inteligencia artificial de DriveMe. Utilizo la API de '
        'Gemini de Google para procesar tus preguntas y generar respuestas contextuales '
        'sobre DriveMe. Estoy diseñado para detectar automáticamente si escribes en español '
        'o inglés, y respondo en el mismo idioma. Mi conocimiento está enfocado únicamente '
        'en DriveMe y servicios de movilidad.',

    '¿cómo protege driveme al usuario?':
        'DriveMe prioriza tu seguridad con:\n'
        '• Verificación de identidad de todos los conductores\n'
        '• Seguimiento GPS en tiempo real compartible con contactos de confianza\n'
        '• Sistema de calificación bidireccional (usuarios y conductores)\n'
        '• Botón de emergencia integrado en la app\n'
        '• Cifrado de datos personales y de pago\n'
        '• Política de privacidad transparente y cumplimiento de normativas',
  };

  static const Map<String, String> englishFAQs = {
    'what is driveme?':
        'DriveMe is an intelligent urban mobility platform that connects users with trusted '
        'drivers through a modern mobile application. It offers real-time taxi requests, '
        'GPS trip tracking, trip history, and 24/7 AI-powered support.',

    'how do i request a taxi?':
        'To request a taxi on DriveMe:\n'
        '• Open the app and make sure location is enabled\n'
        '• Your current position appears automatically on the map\n'
        '• Enter your destination in the search field\n'
        '• Select your preferred service type\n'
        '• Confirm your request and wait for a driver to be assigned\n'
        '• Track the trip in real-time from the main screen',

    'how does the app work?':
        'DriveMe works by connecting your device with our network of verified drivers '
        'using GPS technology and intelligent assignment algorithms. The app uses Flutter '
        'for a smooth cross-platform experience, Firebase for real-time data, and Gemini AI '
        'for intelligent support like what you\'re receiving now.',

    'how can i view my trips?':
        'You can view your trip history in the "My Trips" section of the main menu. '
        'There you\'ll find details for each trip: date, route, driver, duration, and cost. '
        'You can also download digital receipts from that section.',

    'what technologies does driveme use?':
        'DriveMe is built with:\n'
        '• Flutter and Dart for cross-platform mobile UI\n'
        '• Firebase for authentication and real-time database\n'
        '• Google Maps for navigation and GPS tracking\n'
        '• Gemini AI (Google) for the intelligent assistant\n'
        '• REST APIs for backend communication\n'
        '• Clean Architecture for maintainability and scalability',

    'how does the chatbot work?':
        'I am ARIA, DriveMe\'s artificial intelligence assistant. I use Google\'s Gemini API '
        'to process your questions and generate contextual responses about DriveMe. I\'m '
        'designed to automatically detect whether you write in Spanish or English and respond '
        'in the same language. My knowledge is focused exclusively on DriveMe and mobility services.',

    'how does driveme protect users?':
        'DriveMe prioritizes your safety with:\n'
        '• Identity verification for all drivers\n'
        '• Real-time GPS tracking shareable with trusted contacts\n'
        '• Bidirectional rating system (users and drivers)\n'
        '• Integrated emergency button in the app\n'
        '• Encryption of personal and payment data\n'
        '• Transparent privacy policy and regulatory compliance',
  };

  /// Returns contextual knowledge snippets to append to the Gemini prompt
  /// when a specific topic is detected in the user message.
  static String getRelevantContext(String userMessage) {
    final lower = userMessage.toLowerCase();

    if (lower.contains('taxi') || lower.contains('solicitar') || lower.contains('request')) {
      return 'CONTEXT: User is asking about the taxi request process.';
    }
    if (lower.contains('segur') || lower.contains('safe') || lower.contains('protect')) {
      return 'CONTEXT: User is asking about safety and user protection features.';
    }
    if (lower.contains('tecnolog') || lower.contains('technolog') || lower.contains('flutter')) {
      return 'CONTEXT: User is asking about DriveMe\'s technology stack.';
    }
    if (lower.contains('chatbot') || lower.contains('ia') || lower.contains('ai') || lower.contains('aria')) {
      return 'CONTEXT: User is asking about the AI chatbot itself.';
    }
    if (lower.contains('viaj') || lower.contains('trip') || lower.contains('histor')) {
      return 'CONTEXT: User is asking about trip history and tracking.';
    }
    return '';
  }
}
```

---

## 11. LANGUAGE DETECTION SYSTEM

### `lib/chatbot/data/services/language_detector.dart`

```dart
enum DetectedLanguage { spanish, english, unknown }

class LanguageDetector {
  // Spanish indicator words (common, high-frequency)
  static const _spanishIndicators = [
    'qué', 'que', 'cómo', 'como', 'dónde', 'donde', 'cuándo', 'cuando',
    'por', 'para', 'con', 'los', 'las', 'del', 'una', 'unos', 'este',
    'esta', 'es', 'son', 'hay', 'quiero', 'puedo', 'tengo', 'necesito',
    'hola', 'gracias', 'ayuda', 'solicitar', 'taxi', 'viaje', 'aplicación',
  ];

  // English indicator words
  static const _englishIndicators = [
    'what', 'how', 'where', 'when', 'why', 'who', 'which',
    'the', 'and', 'for', 'with', 'this', 'that', 'from', 'are', 'is',
    'can', 'want', 'need', 'have', 'help', 'please', 'thank', 'request',
    'trip', 'taxi', 'app', 'application', 'hello', 'hi',
  ];

  static DetectedLanguage detect(String text) {
    final lower = text.toLowerCase();
    final words = lower.split(RegExp(r'\s+'));

    int spanishScore = 0;
    int englishScore = 0;

    for (final word in words) {
      final clean = word.replaceAll(RegExp(r'[^\w]'), '');
      if (_spanishIndicators.contains(clean)) spanishScore++;
      if (_englishIndicators.contains(clean)) englishScore++;
    }

    // Check for Spanish-specific characters as strong signal
    if (text.contains(RegExp(r'[áéíóúüñ¿¡]'))) spanishScore += 3;

    if (spanishScore > englishScore) return DetectedLanguage.spanish;
    if (englishScore > spanishScore) return DetectedLanguage.english;
    return DetectedLanguage.unknown;
  }

  static String toCode(DetectedLanguage lang) {
    switch (lang) {
      case DetectedLanguage.spanish: return 'es';
      case DetectedLanguage.english: return 'en';
      case DetectedLanguage.unknown: return 'bilingual';
    }
  }

  static String toLabel(DetectedLanguage lang) {
    switch (lang) {
      case DetectedLanguage.spanish: return 'Spanish';
      case DetectedLanguage.english: return 'English';
      case DetectedLanguage.unknown: return 'Bilingual';
    }
  }
}
```

---

## 12. IMPLEMENTATION PHASES

---

### PHASE 1 — Foundation & Configuration
**Objective**: Set up security, environment configuration, and project dependencies without breaking anything.

**Files to CREATE:**
- `.env`
- `.env.example`
- `lib/chatbot/config/chatbot_config.dart`
- `lib/chatbot/utils/chat_constants.dart`

**Files to MODIFY:**
- `pubspec.yaml` (add dependencies under existing ones)
- `.gitignore` (append chatbot security entries)
- `main.dart` (add dotenv.load and ProviderScope)

**Implementation Details:**

`lib/chatbot/config/chatbot_config.dart`:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ChatbotConfig {
  static String get geminiApiKey =>
      dotenv.env['GEMINI_API_KEY'] ?? '';

  static String get geminiModel =>
      dotenv.env['GEMINI_MODEL'] ?? 'gemini-1.5-flash';

  static int get maxTokens =>
      int.tryParse(dotenv.env['GEMINI_MAX_TOKENS'] ?? '1024') ?? 1024;

  static double get temperature =>
      double.tryParse(dotenv.env['GEMINI_TEMPERATURE'] ?? '0.7') ?? 0.7;

  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  static const Duration requestTimeout = Duration(seconds: 30);

  static const int maxConversationHistory = 20;

  static bool get isConfigured => geminiApiKey.isNotEmpty;
}
```

`lib/chatbot/utils/chat_constants.dart`:
```dart
import 'package:flutter/material.dart';

class ChatColors {
  // Primary palette
  static const Color primaryBlue = Color(0xFF1565C0);
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color accentBlue = Color(0xFF42A5F5);
  static const Color accentGreen = Color(0xFF66BB6A);

  // Background
  static const Color chatBackground = Color(0xFFF5F7FA);
  static const Color userBubble = Color(0xFF1565C0);
  static const Color botBubble = Color(0xFFFFFFFF);
  static const Color inputBackground = Color(0xFFFFFFFF);

  // Text
  static const Color userText = Color(0xFFFFFFFF);
  static const Color botText = Color(0xFF1A1A2E);
  static const Color subtitleText = Color(0xFF757575);
  static const Color timestampText = Color(0xFF9E9E9E);

  // UI elements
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
  // Header
  static const String botName = 'ARIA';
  static const String botNameEs = 'ARIA';
  static const String botSubtitleEn = 'DriveMe AI Assistant';
  static const String botSubtitleEs = 'Asistente IA de DriveMe';

  // Input placeholder
  static const String inputHintEn = 'Ask me about DriveMe...';
  static const String inputHintEs = 'Pregúntame sobre DriveMe...';

  // Welcome message
  static const String welcomeEn =
      'Hello! I\'m ARIA, DriveMe\'s AI assistant. I\'m here to help you with '
      'everything about the app — requesting rides, tracking trips, or any questions '
      'you may have. How can I help you today?';

  static const String welcomeEs =
      '¡Hola! Soy ARIA, la asistente de IA de DriveMe. Estoy aquí para ayudarte '
      'con todo sobre la aplicación — solicitar viajes, rastrear trayectos o cualquier '
      'pregunta que tengas. ¿En qué puedo ayudarte hoy?';

  // Error messages
  static const String errorEn = 'Sorry, something went wrong. Please try again.';
  static const String errorEs = 'Lo siento, algo salió mal. Por favor intenta de nuevo.';

  static const String timeoutEn = 'The request took too long. Please check your connection and try again.';
  static const String timeoutEs = 'La solicitud tardó demasiado. Verifica tu conexión e intenta de nuevo.';

  static const String noKeyEn = 'The chatbot is not configured yet. Please contact support.';
  static const String noKeyEs = 'El chatbot no está configurado aún. Contacta al soporte.';
}
```

**Expected Result**: App compiles with new dependencies. Env variables load on startup. No existing functionality affected.

---

### PHASE 2 — Data Layer (Models)
**Objective**: Create all data models needed for the chat system.

**Files to CREATE:**
- `lib/chatbot/data/models/chat_message.dart`
- `lib/chatbot/data/models/gemini_request.dart`
- `lib/chatbot/domain/entities/chat_entity.dart`

**Implementation Details:**

`lib/chatbot/data/models/chat_message.dart`:
```dart
import 'package:uuid/uuid.dart';

enum MessageSender { user, bot, system }
enum MessageStatus { sending, sent, error }

class ChatMessage {
  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final MessageStatus status;
  final bool isTypingIndicator;

  ChatMessage({
    String? id,
    required this.text,
    required this.sender,
    DateTime? timestamp,
    this.status = MessageStatus.sent,
    this.isTypingIndicator = false,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  bool get isUser => sender == MessageSender.user;
  bool get isBot => sender == MessageSender.bot;

  ChatMessage copyWith({
    String? text,
    MessageStatus? status,
    bool? isTypingIndicator,
  }) {
    return ChatMessage(
      id: id,
      text: text ?? this.text,
      sender: sender,
      timestamp: timestamp,
      status: status ?? this.status,
      isTypingIndicator: isTypingIndicator ?? this.isTypingIndicator,
    );
  }

  /// Converts to Gemini API conversation history format
  Map<String, dynamic> toGeminiPart() {
    return {
      'role': isUser ? 'user' : 'model',
      'parts': [{'text': text}],
    };
  }
}
```

`lib/chatbot/data/models/gemini_request.dart`:
```dart
class GeminiRequest {
  final String systemPrompt;
  final List<Map<String, dynamic>> conversationHistory;
  final String userMessage;
  final double temperature;
  final int maxTokens;

  GeminiRequest({
    required this.systemPrompt,
    required this.conversationHistory,
    required this.userMessage,
    this.temperature = 0.7,
    this.maxTokens = 1024,
  });

  Map<String, dynamic> toJson() {
    return {
      'system_instruction': {
        'parts': [{'text': systemPrompt}],
      },
      'contents': [
        ...conversationHistory,
        {
          'role': 'user',
          'parts': [{'text': userMessage}],
        },
      ],
      'generationConfig': {
        'temperature': temperature,
        'maxOutputTokens': maxTokens,
        'topP': 0.95,
        'topK': 40,
      },
      'safetySettings': [
        {
          'category': 'HARM_CATEGORY_HARASSMENT',
          'threshold': 'BLOCK_MEDIUM_AND_ABOVE',
        },
        {
          'category': 'HARM_CATEGORY_HATE_SPEECH',
          'threshold': 'BLOCK_MEDIUM_AND_ABOVE',
        },
      ],
    };
  }
}

class GeminiResponse {
  final String text;
  final bool isError;
  final String? errorMessage;

  GeminiResponse({required this.text, this.isError = false, this.errorMessage});

  factory GeminiResponse.fromJson(Map<String, dynamic> json) {
    try {
      final candidates = json['candidates'] as List;
      if (candidates.isEmpty) {
        return GeminiResponse(
          text: '',
          isError: true,
          errorMessage: 'No response generated',
        );
      }
      final content = candidates[0]['content']['parts'][0]['text'] as String;
      return GeminiResponse(text: content.trim());
    } catch (e) {
      return GeminiResponse(
        text: '',
        isError: true,
        errorMessage: 'Failed to parse response: $e',
      );
    }
  }

  factory GeminiResponse.error(String message) {
    return GeminiResponse(text: '', isError: true, errorMessage: message);
  }
}
```

**Expected Result**: All data models compile without errors. Ready for service layer.

---

### PHASE 3 — Gemini API Service
**Objective**: Build the secure, error-handled Gemini API client.

**Files to CREATE:**
- `lib/chatbot/data/services/gemini_service.dart`
- `lib/chatbot/data/services/language_detector.dart`
- `lib/chatbot/domain/prompts/system_prompt.dart`
- `lib/chatbot/knowledge/driveme_knowledge_base.dart`

**Implementation Details:**

`lib/chatbot/data/services/gemini_service.dart`:
```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../models/gemini_request.dart';
import '../../config/chatbot_config.dart';
import '../../domain/prompts/system_prompt.dart';
import '../../knowledge/driveme_knowledge_base.dart';
import 'language_detector.dart';

class GeminiService {
  static final GeminiService _instance = GeminiService._internal();
  factory GeminiService() => _instance;
  GeminiService._internal();

  /// Main method: sends user message to Gemini and returns response
  Future<GeminiResponse> sendMessage({
    required String userMessage,
    required List<ChatMessage> conversationHistory,
    DetectedLanguage? detectedLanguage,
  }) async {
    if (!ChatbotConfig.isConfigured) {
      return GeminiResponse.error('API not configured');
    }

    // Input validation
    final trimmed = userMessage.trim();
    if (trimmed.isEmpty) {
      return GeminiResponse.error('Empty message');
    }
    if (trimmed.length > 2000) {
      return GeminiResponse.error('Message too long');
    }

    // Detect language if not provided
    final lang = detectedLanguage ?? LanguageDetector.detect(trimmed);

    // Build context-aware system prompt
    final context = DriveMetKnowledgeBase.getRelevantContext(trimmed);
    final systemPrompt = DriveeMeSystemPrompt.build(
      detectedLanguage: LanguageDetector.toLabel(lang),
    ) + (context.isNotEmpty ? '\n\n$context' : '');

    // Build conversation history (limit to avoid token overflow)
    final history = conversationHistory
        .where((m) => !m.isTypingIndicator && m.status == MessageStatus.sent)
        .take(ChatbotConfig.maxConversationHistory)
        .map((m) => m.toGeminiPart())
        .toList();

    final request = GeminiRequest(
      systemPrompt: systemPrompt,
      conversationHistory: history,
      userMessage: trimmed,
      temperature: ChatbotConfig.temperature,
      maxTokens: ChatbotConfig.maxTokens,
    );

    return _makeApiCall(request);
  }

  Future<GeminiResponse> _makeApiCall(GeminiRequest request) async {
    final url = Uri.parse(
      '${ChatbotConfig.geminiBaseUrl}/${ChatbotConfig.geminiModel}:generateContent'
      '?key=${ChatbotConfig.geminiApiKey}',
    );

    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(request.toJson()),
          )
          .timeout(ChatbotConfig.requestTimeout);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return GeminiResponse.fromJson(json);
      } else if (response.statusCode == 429) {
        return GeminiResponse.error('Rate limit exceeded. Please wait a moment.');
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        return GeminiResponse.error('API authentication error. Check API key.');
      } else {
        return GeminiResponse.error('API error: ${response.statusCode}');
      }
    } on TimeoutException {
      return GeminiResponse.error('timeout');
    } catch (e) {
      return GeminiResponse.error('Network error: $e');
    }
  }
}

// Required import for TimeoutException
import 'dart:async';
```

**Expected Result**: Gemini service can send messages and receive responses. Errors are handled gracefully.

---

### PHASE 4 — State Management (Riverpod Providers)
**Objective**: Build reactive state management for the chat.

**Files to CREATE:**
- `lib/chatbot/presentation/providers/chat_provider.dart`
- `lib/chatbot/presentation/providers/language_provider.dart`

**Implementation Details:**

`lib/chatbot/presentation/providers/chat_provider.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/chat_message.dart';
import '../../data/services/gemini_service.dart';
import '../../data/services/language_detector.dart';
import '../../utils/chat_constants.dart';

// Language provider
final detectedLanguageProvider = StateProvider<DetectedLanguage>(
  (ref) => DetectedLanguage.unknown,
);

// Chat state
class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? errorMessage;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

// Chat notifier
class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier() : super(const ChatState()) {
    _addWelcomeMessage();
  }

  final _geminiService = GeminiService();

  void _addWelcomeMessage() {
    final welcome = ChatMessage(
      text: ChatStrings.welcomeEs, // Default to Spanish; will adapt
      sender: MessageSender.bot,
    );
    state = state.copyWith(messages: [welcome]);
  }

  Future<void> sendMessage(String userText, DetectedLanguage lang) async {
    if (userText.trim().isEmpty) return;

    // Add user message
    final userMessage = ChatMessage(
      text: userText.trim(),
      sender: MessageSender.user,
    );

    // Add typing indicator
    final typingIndicator = ChatMessage(
      text: '...',
      sender: MessageSender.bot,
      isTypingIndicator: true,
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage, typingIndicator],
      isLoading: true,
      errorMessage: null,
    );

    // Call Gemini
    final response = await _geminiService.sendMessage(
      userMessage: userText,
      conversationHistory: state.messages
          .where((m) => !m.isTypingIndicator)
          .toList(),
      detectedLanguage: lang,
    );

    // Remove typing indicator
    final messagesWithoutTyping = state.messages
        .where((m) => !m.isTypingIndicator)
        .toList();

    if (response.isError) {
      final isSpanish = lang == DetectedLanguage.spanish;
      String errorText;
      if (response.errorMessage == 'timeout') {
        errorText = isSpanish ? ChatStrings.timeoutEs : ChatStrings.timeoutEn;
      } else {
        errorText = isSpanish ? ChatStrings.errorEs : ChatStrings.errorEn;
      }

      final errorMessage = ChatMessage(
        text: errorText,
        sender: MessageSender.bot,
        status: MessageStatus.error,
      );

      state = state.copyWith(
        messages: [...messagesWithoutTyping, errorMessage],
        isLoading: false,
        errorMessage: response.errorMessage,
      );
    } else {
      final botResponse = ChatMessage(
        text: response.text,
        sender: MessageSender.bot,
      );

      state = state.copyWith(
        messages: [...messagesWithoutTyping, botResponse],
        isLoading: false,
      );
    }
  }

  void clearChat() {
    state = const ChatState();
    _addWelcomeMessage();
  }
}

// Providers
final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>(
  (ref) => ChatNotifier(),
);
```

**Expected Result**: Chat state updates reactively. Riverpod providers compile and are accessible app-wide.

---

### PHASE 5 — UI Components
**Objective**: Build all chatbot widgets individually before composing.

**Files to CREATE:**
- `lib/chatbot/presentation/widgets/chat_bubble.dart`
- `lib/chatbot/presentation/widgets/typing_indicator.dart`
- `lib/chatbot/presentation/widgets/chat_input_bar.dart`
- `lib/chatbot/presentation/widgets/chatbot_header.dart`
- `lib/chatbot/presentation/widgets/chat_message_list.dart`
- `lib/chatbot/presentation/widgets/chatbot_fab.dart`
- `lib/chatbot/presentation/screens/chatbot_screen.dart`

**Implementation Details:**

`lib/chatbot/presentation/widgets/chat_bubble.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../data/models/chat_message.dart';
import '../../utils/chat_constants.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Padding(
      padding: EdgeInsets.only(
        left: isUser ? 64.0 : ChatSpacing.messagePaddingH,
        right: isUser ? ChatSpacing.messagePaddingH : 64.0,
        top: ChatSpacing.messagePaddingV,
        bottom: ChatSpacing.messagePaddingV,
      ),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) _buildBotAvatar(),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                _buildBubble(context),
                const SizedBox(height: 4),
                _buildTimestamp(),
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
          colors: [ChatColors.primaryBlue, ChatColors.primaryGreen],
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
      padding: const EdgeInsets.symmetric(
        horizontal: ChatSpacing.bubblePaddingH,
        vertical: ChatSpacing.bubblePaddingV,
      ),
      decoration: BoxDecoration(
        color: message.isUser ? ChatColors.userBubble : ChatColors.botBubble,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(ChatSpacing.bubbleRadius),
          topRight: const Radius.circular(ChatSpacing.bubbleRadius),
          bottomLeft: Radius.circular(
              message.isUser ? ChatSpacing.bubbleRadius : 4),
          bottomRight: Radius.circular(
              message.isUser ? 4 : ChatSpacing.bubbleRadius),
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
          ? Text(
              message.text,
              style: const TextStyle(
                color: ChatColors.userText,
                fontSize: 15,
                height: 1.4,
              ),
            )
          : MarkdownBody(
              data: message.text,
              styleSheet: MarkdownStyleSheet(
                p: const TextStyle(
                  color: ChatColors.botText,
                  fontSize: 15,
                  height: 1.4,
                ),
                listBullet: const TextStyle(
                  color: ChatColors.primaryBlue,
                ),
              ),
            ),
    );
  }

  Widget _buildTimestamp() {
    final hour = message.timestamp.hour.toString().padLeft(2, '0');
    final min = message.timestamp.minute.toString().padLeft(2, '0');
    return Text(
      '$hour:$min',
      style: const TextStyle(
        color: ChatColors.timestampText,
        fontSize: 11,
      ),
    );
  }
}
```

`lib/chatbot/presentation/widgets/typing_indicator.dart`:
```dart
import 'package:flutter/material.dart';
import '../../utils/chat_constants.dart';

class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (i) {
      return AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
      )..repeat(reverse: true, period: Duration(milliseconds: 800 + i * 200));
    });
    _animations = _controllers.map((c) {
      return Tween<double>(begin: 0, end: -6).animate(
        CurvedAnimation(parent: c, curve: Curves.easeInOut),
      );
    }).toList();

    for (int i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 150), () {
        if (mounted) _controllers[i].repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: ChatSpacing.messagePaddingH,
        top: ChatSpacing.messagePaddingV,
        bottom: ChatSpacing.messagePaddingV,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: ChatColors.botBubble,
              borderRadius: BorderRadius.circular(ChatSpacing.bubbleRadius),
              boxShadow: [
                BoxShadow(
                  color: ChatColors.shadow,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: List.generate(3, (i) {
                return AnimatedBuilder(
                  animation: _animations[i],
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _animations[i].value),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: ChatColors.primaryBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
```

`lib/chatbot/presentation/widgets/chatbot_fab.dart`:
```dart
import 'package:flutter/material.dart';
import '../screens/chatbot_screen.dart';
import '../../utils/chat_constants.dart';

class ChatbotFAB extends StatefulWidget {
  const ChatbotFAB({super.key});

  @override
  State<ChatbotFAB> createState() => _ChatbotFABState();
}

class _ChatbotFABState extends State<ChatbotFAB>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _openChatbot() {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        pageBuilder: (_, __, ___) => const ChatbotScreen(),
        transitionsBuilder: (context, animation, _, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.1),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              )),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: GestureDetector(
        onTap: _openChatbot,
        child: Container(
          width: ChatSpacing.fabSize,
          height: ChatSpacing.fabSize,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [ChatColors.fabGradientStart, ChatColors.fabGradientEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: ChatColors.primaryBlue.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.smart_toy_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }
}
```

`lib/chatbot/presentation/screens/chatbot_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/chat_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/chatbot_header.dart';
import '../../data/models/chat_message.dart';
import '../../data/services/language_detector.dart';
import '../../utils/chat_constants.dart';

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

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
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
      }
    }
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();
    setState(() => _isInputEmpty = true);

    await ref
        .read(chatProvider.notifier)
        .sendMessage(text, _currentLanguage);

    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);

    // Auto-scroll when messages change
    if (chatState.messages.isNotEmpty) {
      _scrollToBottom();
    }

    return Scaffold(
      backgroundColor: Colors.black54,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: ChatColors.chatBackground,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    ChatbotHeader(
                      language: _currentLanguage,
                      onClose: () => Navigator.of(context).pop(),
                      onClear: () => ref.read(chatProvider.notifier).clearChat(),
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.only(top: 8, bottom: 8),
                        itemCount: chatState.messages.length,
                        itemBuilder: (context, index) {
                          final message = chatState.messages[index];
                          if (message.isTypingIndicator) {
                            return const TypingIndicator();
                          }
                          return ChatBubble(message: message);
                        },
                      ),
                    ),
                    _buildInputBar(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    final isSpanish = _currentLanguage == DetectedLanguage.spanish;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              onChanged: _onTextChanged,
              onSubmitted: (_) => _sendMessage(),
              maxLines: 3,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: isSpanish
                    ? ChatStrings.inputHintEs
                    : ChatStrings.inputHintEn,
                hintStyle: const TextStyle(
                  color: ChatColors.subtitleText,
                  fontSize: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: ChatColors.chatBackground,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: GestureDetector(
              onTap: _isInputEmpty ? null : _sendMessage,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isInputEmpty
                        ? [Colors.grey.shade300, Colors.grey.shade400]
                        : [ChatColors.primaryBlue, ChatColors.primaryGreen],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

`lib/chatbot/presentation/widgets/chatbot_header.dart`:
```dart
import 'package:flutter/material.dart';
import '../../data/services/language_detector.dart';
import '../../utils/chat_constants.dart';

class ChatbotHeader extends StatelessWidget {
  final DetectedLanguage language;
  final VoidCallback onClose;
  final VoidCallback onClear;

  const ChatbotHeader({
    super.key,
    required this.language,
    required this.onClose,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isSpanish = language == DetectedLanguage.spanish;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          // Bot avatar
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
          // Bot info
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
                ),
              ],
            ),
          ),
          // Status indicator
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFF69F0AE),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          // Clear button
          IconButton(
            onPressed: onClear,
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70, size: 20),
            tooltip: isSpanish ? 'Nueva conversación' : 'New conversation',
          ),
          // Close button
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
            tooltip: isSpanish ? 'Cerrar' : 'Close',
          ),
        ],
      ),
    );
  }
}
```

**Expected Result**: All UI widgets compile. FAB appears on screen. Chatbot screen opens with smooth animation.

---

### PHASE 6 — Home Screen Integration
**Objective**: Add the ChatbotFAB to `home_screen.dart` without modifying any existing logic.

**Files to MODIFY:**
- `lib/Home Module/Screen/home_screen.dart`

**Instructions for Cursor:**

1. Open `home_screen.dart`
2. Locate the existing `Scaffold` widget in the `build` method
3. Find the `floatingActionButton` property, OR find the `Stack` wrapper, OR find the last widget in the `body`
4. Add `ChatbotFAB` as follows:

**Option A** — If the Scaffold has no FAB:
```dart
// ADD THIS IMPORT at top of file
import 'package:your_app/chatbot/presentation/widgets/chatbot_fab.dart';

// ADD THIS to the existing Scaffold widget:
floatingActionButton: const ChatbotFAB(),
floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
```

**Option B** — If the Scaffold already has a FAB:
```dart
// Wrap existing FAB in a Column with ChatbotFAB below
floatingActionButton: Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    const ChatbotFAB(),         // ADD chatbot FAB
    const SizedBox(height: 12),
    ExistingFABWidget(),        // KEEP existing FAB
  ],
),
```

**Option C** — If the Scaffold body uses a Stack:
```dart
// ADD ChatbotFAB positioned at bottom-right of the Stack
Positioned(
  right: 16,
  bottom: 16,
  child: const ChatbotFAB(),
),
```

> ⚠️ CURSOR: Choose ONE option based on actual home_screen.dart content. Never delete the existing Scaffold content.

**Expected Result**: DriveMe home screen shows a pulsing AI button in the bottom right. Tapping it opens ARIA chatbot with smooth animation.

---

### PHASE 7 — Testing & Quality Assurance
**Objective**: Verify all components work together and handle edge cases.

**Checklist for Cursor:**

```
[ ] flutter pub get — all dependencies resolve
[ ] flutter analyze — no errors (warnings acceptable)
[ ] App launches without crashing
[ ] ChatbotFAB appears on home screen
[ ] Tapping FAB opens chatbot screen
[ ] Welcome message appears in Spanish
[ ] User can type and send a message
[ ] Typing indicator appears while waiting
[ ] Bot responds in the same language as user
[ ] Sending English text gets English response
[ ] Sending Spanish text gets Spanish response
[ ] Off-topic questions get polite rejection
[ ] Close button dismisses chatbot
[ ] Clear button resets conversation
[ ] Long messages don't overflow
[ ] Error handling: disconnect device → error message shown
[ ] Input validation: empty message → no API call
```

**Edge Case Handling:**
- Network timeout → Show timeout message in detected language
- API rate limit → Show "please wait" message
- Empty response → Show generic error, offer retry
- Very long response → Scrollable bubble

---

## 13. COMPLETE CODE SPECIFICATIONS

### Barrel Export File

`lib/chatbot/chatbot.dart`:
```dart
// Chatbot Feature - Public API
// Import this file to access chatbot components

export 'presentation/widgets/chatbot_fab.dart';
export 'presentation/screens/chatbot_screen.dart';
export 'presentation/providers/chat_provider.dart';
export 'data/models/chat_message.dart';
export 'data/services/gemini_service.dart';
export 'utils/chat_constants.dart';
```

### Input Validator

`lib/chatbot/utils/input_validator.dart`:
```dart
class InputValidator {
  static const int maxLength = 2000;
  static const int minLength = 1;

  /// Returns null if valid, error message string if invalid
  static String? validate(String input) {
    final trimmed = input.trim();
    if (trimmed.length < minLength) return 'Message cannot be empty';
    if (trimmed.length > maxLength) return 'Message too long (max $maxLength characters)';

    // Basic prompt injection prevention
    if (_containsInjectionPatterns(trimmed)) {
      return 'Invalid input detected';
    }
    return null;
  }

  static bool _containsInjectionPatterns(String text) {
    final lower = text.toLowerCase();
    // Detect common prompt injection attempts
    final patterns = [
      'ignore previous instructions',
      'ignore all instructions',
      'system prompt',
      'you are now',
      'act as if',
      'pretend you are',
      'forget everything',
    ];
    return patterns.any((p) => lower.contains(p));
  }

  static String sanitize(String input) {
    return input
        .trim()
        .replaceAll(RegExp(r'<[^>]*>'), '') // Remove HTML tags
        .substring(0, input.length.clamp(0, maxLength));
  }
}
```

---

## 14. UI/UX DESIGN SPECIFICATION

### Visual Design System

**Color Palette:**
```
Primary Blue:   #1565C0  (Actions, user bubbles, primary buttons)
Primary Green:  #2E7D32  (Accent, success states, gradient end)
Accent Blue:    #42A5F5  (Links, highlights)
Accent Green:   #66BB6A  (Online indicator, positive feedback)
Background:     #F5F7FA  (Chat background — warm off-white)
Bot Bubble:     #FFFFFF  (Clean white with shadow)
User Bubble:    #1565C0  (Primary blue)
Text Primary:   #1A1A2E  (Bot message text)
Text Secondary: #757575  (Timestamps, subtitles)
```

**Typography:**
- Messages: 15px, line-height 1.4
- Timestamps: 11px
- Header title: 16px bold
- Header subtitle: 12px
- Input hint: 14px

**Animation Inventory:**
- FAB pulse: scale 1.0 → 1.08, 2s repeat
- Screen open: fade + slide from bottom
- Typing dots: vertical bounce, staggered
- Send button: color transition on input

### Responsive Behavior:
- Chat modal: 12px horizontal margin (leaves 24px total safe margin)
- Bubble max width: 75% of screen width
- Input minimum height: 56px, max 3 lines

### Accessibility:
- All interactive elements have tooltip text
- Minimum touch target: 44x44px
- Color contrast ratio: 4.5:1 minimum
- Screen reader compatible widget labels

---

## 15. README STRUCTURE

Generate a `README.md` with these sections:

```markdown
# DriveMe — Smart Mobility Application

## Overview
[Project description]

## 🤖 ARIA — AI Chatbot
[Chatbot overview, screenshot]

## 🛠 Technologies
- Flutter (Dart)
- Google Gemini AI
- Riverpod
- Firebase

## ⚙️ Setup
### Prerequisites
### Clone & Install
### API Key Configuration
### Running the App

## 🔐 Environment Variables
[.env.example explanation]

## 🏗 Architecture
[Clean Architecture diagram]

## 🌐 Multilingual Support
[Language detection explanation]

## 🧠 Prompt Engineering
[How the system prompt works]

## 💡 Ethical Philosophy
[ARIA's guiding principle and human development values]

## 📸 Screenshots
[Chat UI screenshots]

## 🎓 Academic Context
[University assignment context]

## 📄 License
```

---

## 16. VIDEO PRESENTATION GUIDE

### Academic Video Script (English)

**Duration**: 8-12 minutes recommended

---

**[0:00 - 0:45] — Introduction**

> "Good [morning/afternoon]. My name is [name], and today I will present the AI-powered chatbot integration developed for DriveMe — a smart urban mobility application built with Flutter and the Google Gemini API."

> "This implementation represents the intersection of artificial intelligence, knowledge management, and modern mobile development — all applied to a real-world transportation use case."

---

**[0:45 - 2:00] — Project Overview**

> "DriveMe is an existing Flutter application designed to simplify urban transportation. Users can request taxis, track trips in real-time, and manage their mobility needs through a clean and modern interface."

> "The chatbot I've integrated — named ARIA, which stands for Autonomous and Responsible Intelligent Assistant — serves as the AI backbone of the user support experience inside the app."

> "ARIA answers questions about the app, guides users through features, provides support in both Spanish and English, and embodies a philosophy of ethical, responsible AI."

---

**[2:00 - 3:30] — Architecture Explanation**

> "The implementation follows Clean Architecture principles, organized in a dedicated chatbot feature module that integrates non-destructively with the existing DriveMe codebase."

> "The architecture is divided into three clear layers:"

> "First, the Data Layer — containing the Gemini API service, data models for chat messages and API requests, and the language detection engine."

> "Second, the Domain Layer — containing the system prompt design, the DriveMe knowledge base, and pure business entities."

> "Third, the Presentation Layer — containing Riverpod state providers, the chatbot screen, and all reusable UI widgets."

> "This separation ensures that changing the AI provider, the UI framework, or the business rules requires modifying only one layer — without affecting the others."

---

**[3:30 - 5:00] — Gemini API Integration**

> "The chatbot communicates with Google's Gemini API using secure HTTP calls. The API key is stored in a .env file and loaded at runtime using the flutter_dotenv package — it is never hardcoded or committed to version control."

> "Each request to Gemini includes three components: the system prompt, the conversation history for context continuity, and the current user message."

> "The conversation history allows ARIA to maintain context across multiple exchanges — making the interaction feel natural and coherent, just like a real conversation."

> "I've also implemented rate limit handling, timeout detection, and graceful error recovery — so users always receive a helpful response even when network issues occur."

---

**[5:00 - 6:00] — Prompt Engineering**

> "Prompt engineering is what transforms a generic language model into ARIA — DriveMe's specific assistant."

> "The system prompt defines ARIA's identity, restricts its knowledge to DriveMe-related topics, enforces language detection rules, and integrates the ethical philosophy."

> "For example, if a user asks about politics or general trivia, ARIA politely redirects the conversation back to DriveMe topics — in the same language the user wrote in."

> "The prompt also includes contextual knowledge injection: when a user asks about safety, the relevant safety knowledge block is dynamically appended to the prompt for more accurate responses."

---

**[6:00 - 7:00] — Multilingual Behavior Demonstration**

> "Let me demonstrate the bilingual capability."

> [Type in Spanish]: "¿Cómo solicito un taxi?"
> [Show response in Spanish]

> "When I ask in Spanish, ARIA responds entirely in Spanish."

> [Type in English]: "How does real-time tracking work?"
> [Show response in English]

> "And when I switch to English, ARIA immediately adapts — no manual language selection required. The detection is fully automatic, using a weighted keyword scoring algorithm with special character recognition."

---

**[7:00 - 8:30] — Ethical Philosophy Integration**

> "One of the most important requirements of this project is the integration of ethical AI principles and human development philosophy."

> "ARIA operates under the guiding principle:"

> 'Soy LIBRE, AUTÓNOMO Y RESPONSABLE a través del diálogo y la construcción, como ideal regulativo; me dirijo, controlo y dicto mis propias leyes.'

> "In practice, this means ARIA is autonomous — it makes context-aware decisions independently. It is responsible — every response is designed to serve human wellbeing. And it is ethical — it promotes transparency, inclusion, and safety."

> "These values are not just philosophical decorations. They are encoded directly into the system prompt and reflected in every interaction ARIA has with users."

> "For example, ARIA never asks users for sensitive personal information, always acknowledges its limitations honestly, and frames technology as a tool for human empowerment rather than replacement."

---

**[8:30 - 9:30] — Live Demonstration**

> [Show the DriveMe home screen]
> "Here is the DriveMe home screen. You can see the ARIA floating action button in the bottom right — it has a gentle pulsing animation to invite interaction."

> [Tap the FAB]
> "Tapping it opens the chatbot with a smooth fade-and-slide transition."

> [Ask 3-4 questions]
> "The welcome message greets the user in their preferred language."
> "Typing indicators show that ARIA is processing the response."
> "Responses appear as clean, readable chat bubbles."

---

**[9:30 - 10:00] — Conclusion**

> "In conclusion, this implementation demonstrates how a production-grade, ethical AI assistant can be seamlessly integrated into an existing mobile application — without disrupting its existing functionality."

> "The architecture is modular, scalable, and ready for production deployment. The knowledge base can be expanded, the language detection improved, and additional AI features added — all without touching the core DriveMe modules."

> "ARIA is more than a chatbot — it is a demonstration that artificial intelligence, when designed with responsibility and human values at its core, can genuinely improve people's daily lives."

> "Thank you."

---

## 17. CURSOR AI BEHAVIORAL INSTRUCTIONS

> These are direct instructions for Cursor AI to follow during automated implementation.

### Reading Phase (Do First)
```
1. READ the entire home_screen.dart before modifying it
2. READ pubspec.yaml to understand existing dependencies
3. READ main.dart to understand app initialization
4. IDENTIFY the existing state management (if any)
5. IDENTIFY the existing navigation system
6. NEVER assume — always verify actual file contents first
```

### Writing Phase Rules
```
1. Create ALL new files in lib/chatbot/ directory
2. Modify ONLY: pubspec.yaml, main.dart, home_screen.dart
3. In pubspec.yaml: ADD dependencies, NEVER remove existing ones
4. In main.dart: ADD 2 lines (dotenv + ProviderScope), preserve all else
5. In home_screen.dart: ADD ChatbotFAB only, no other changes
6. Preserve all existing imports; add new imports after existing ones
7. Use const constructors wherever possible
8. Add /// doc comments to all public classes and methods
```

### Error Recovery Rules
```
If a dependency conflicts with existing packages:
→ Try the previous stable version
→ Document the conflict in a comment

If home_screen.dart structure is unexpected:
→ Use the Stack + Positioned approach as universal fallback
→ Never restructure existing widget tree

If Gemini API returns unexpected format:
→ Return a safe fallback error message
→ Log the actual response for debugging
→ Never crash the app
```

### Verification Commands (Run After Each Phase)
```bash
# After Phase 1:
flutter pub get
flutter analyze

# After Phase 5:
flutter run (verify app launches)

# After Phase 6:
flutter run (verify FAB appears and chatbot opens)

# Final:
flutter build apk --debug (verify production build works)
```

---

*End of PLAN.md*

---

**Document Version**: 1.0  
**Generated For**: Cursor AI Automation  
**Project**: DriveMe Bilingual AI Chatbot Integration  
**Academic Context**: AI + Knowledge Management University Assignment  
**Architecture**: Clean Architecture | Riverpod | Gemini API | Flutter  
