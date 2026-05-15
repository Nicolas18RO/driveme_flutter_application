# DriveMe

> Aplicación de movilidad urbana inteligente construida con Flutter, con asistente IA bilingüe integrado.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![Gemini](https://img.shields.io/badge/Gemini_API-2.0_flash-4285F4?logo=google&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-state_management-00BCD4)

---

## Contenido

- [Descripción](#descripción)
- [Asistente ARIA](#asistente-aria)
- [Arquitectura del chatbot](#arquitectura-del-chatbot)
- [Configuración de Gemini](#configuración-de-gemini)
- [Variables de entorno](#variables-de-entorno)
- [Idiomas](#idiomas)
- [Ejecución](#ejecución)
- [Capturas](#capturas)

---

## Descripción

DriveMe es una aplicación Flutter centrada en movilidad urbana: solicitud de taxis, seguimiento en tiempo real, historial de viajes y experiencia digital moderna. El proyecto sigue arquitectura limpia con separación por módulos y estado manejado con Riverpod.

---

## Asistente ARIA

**ARIA** (Autonomous and Responsible Intelligent Assistant) es el chatbot IA integrado en la pantalla de inicio del cliente.

- Punto de entrada: botón flotante con ícono de robot en [`lib/Home Module/Screen/home_screen.dart`](lib/Home%20Module/Screen/home_screen.dart)
- Al tocarlo se abre el chat como modal sobre la pantalla actual
- Responde preguntas sobre DriveMe, guía al usuario en la app y rechaza temas no relacionados de forma educada
- Soporta **español** e **inglés** con detección automática de idioma

ARIA opera bajo el principio:

> *"Soy LIBRE, AUTÓNOMA Y RESPONSABLE a través del diálogo y la construcción, como ideal regulativo; me dirijo, controlo y dicto mis propias leyes."*

---

## Arquitectura del chatbot

Todo el código del chatbot está aislado en [`lib/chatbot/`](lib/chatbot/) y no interfiere con los módulos existentes de DriveMe.

```
lib/chatbot/
├── config/          # Configuración de API y constantes de UI
├── data/
│   ├── models/      # ChatMessage, GeminiRequest/Response
│   └── services/    # Cliente REST de Gemini, detector de idioma
├── domain/
│   ├── entities/    # Entidades puras de dominio
│   └── prompts/     # System prompt bilingüe para Gemini
├── knowledge/       # Base de conocimiento de DriveMe (FAQs)
├── presentation/
│   ├── providers/   # Providers de Riverpod (estado del chat)
│   ├── screens/     # ChatbotScreen (modal)
│   └── widgets/     # ChatBubble, TypingIndicator, FAB, Header
└── utils/           # Colores, constantes, validador de input
```

Barrel export disponible en:

```dart
import 'package:drive_me_application_v02/chatbot/chatbot.dart';
```

---

## Configuración de Gemini

1. Obtén una clave de API en [Google AI Studio](https://aistudio.google.com/app/apikey).
2. Consulta [`.env.example`](.env.example) como referencia de las variables disponibles.
3. Edita el archivo [`assets/chatbot.env`](assets/chatbot.env) y asigna tu `GEMINI_API_KEY`.

> ⚠️ **Seguridad**: `--dart-define`.

El modelo por defecto es `gemini-2.0-flash`. Puedes cambiarlo con la variable `GEMINI_MODEL` si tu clave tiene acceso a otro modelo.

---

## Variables de entorno

| Variable | Descripción | Ejemplo |
|---|---|---|
| `GEMINI_API_KEY` | Clave de la API de Gemini | `AIza...` |
| `GEMINI_MODEL` | ID del modelo | `gemini-2.0-flash` |
| `GEMINI_MAX_TOKENS` | Máximo de tokens de salida | `512` |
| `GEMINI_TEMPERATURE` | Temperatura (0.0–1.0) | `0.7` |

---

## Idiomas

- El mensaje de bienvenida inicial está fijo en **español**.
- El usuario puede escribir en **español** o **inglés**; ARIA detecta el idioma automáticamente mediante análisis heurístico y responde siempre en el mismo idioma del mensaje recibido.
- El comportamiento bilingüe está reforzado en el system prompt enviado a Gemini en cada solicitud.

---

## Ejecución

```bash
# Instalar dependencias
flutter pub get

# Ejecutar en modo debug
flutter run
```

---

## Capturas

---

Documentación base de Flutter: [docs.flutter.dev](https://docs.flutter.dev/)
