# drive_me_application_v02 (DriveMe)

Aplicación Flutter de movilidad urbana.

## DriveMe AI (chatbot ARIA)

El asistente **ARIA** está integrado en la pantalla de inicio del cliente ([`lib/Home Module/Screen/home_screen.dart`](lib/Home%20Module/Screen/home_screen.dart)): botón flotante con icono de robot que abre el chat en modal.

### Arquitectura

- Código aislado en [`lib/chatbot/`](lib/chatbot/): configuración, modelos, servicios (Gemini REST), prompts, base de conocimiento y capa de presentación (Riverpod + widgets).
- Import opcional del barrel: `package:drive_me_application_v02/chatbot/chatbot.dart`.

### Configuración de Gemini

1. Obtén una clave en [Google AI Studio](https://aistudio.google.com/app/apikey).
2. Copia [`.env.example`](.env.example) como referencia de variables.
3. Edita el archivo versionado [`assets/chatbot.env`](assets/chatbot.env) y asigna `GEMINI_API_KEY` (no subas claves reales a repositorios públicos; para producción usa secretos de CI/CD o `--dart-define`).
4. Modelo por defecto: `gemini-2.0-flash` (cámbialo con `GEMINI_MODEL` si tu clave usa otro).

Variables soportadas:

| Variable | Descripción |
|----------|-------------|
| `GEMINI_API_KEY` | Clave de la API Gemini |
| `GEMINI_MODEL` | Id del modelo (p. ej. `gemini-2.0-flash`) |
| `GEMINI_MAX_TOKENS` | Máximo de tokens de salida |
| `GEMINI_TEMPERATURE` | Temperatura (0.0–1.0) |

### Idiomas

- El primer mensaje del bot es fijo en **español** (bienvenida e idea filosófica).
- El usuario puede escribir en **español** o **inglés**; el modelo responde en el mismo idioma (detección heurística + reglas en el system prompt).

### Ejecución

```bash
flutter pub get
flutter run
```

### Capturas (opcional)

Añade aquí capturas del mapa con el FAB del chatbot y de la conversación abierta cuando las tengas.

---

Proyecto Flutter base: ver documentación oficial de [Flutter](https://docs.flutter.dev/).
