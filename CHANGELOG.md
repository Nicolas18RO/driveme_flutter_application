# Bitácora de Cambios (Changelog) — DriveMe

Todas las modificaciones notables realizadas al aplicativo **DriveMe** (Proyecto de Grado - Ingeniería de Sistemas, Universidad de Cundinamarca, PGC 8) se documentan en este archivo conforme al estándar *Keep a Changelog*.

---

## [1.1.0] - 2026-09-18

### 🏙️ Enfoque Territorial en Villa de San Diego de Ubaté
- **Geolocalización y Cartografía Centrada en Ubaté:**
  - Erradicación del 100% de coordenadas por defecto de Bogotá (`4.6097, -74.0817`) en `HomePasajeroView`, `HomeConductorView`, `SolicitarViajeView` y `RequestRideScreen`.
  - Reemplazo por las coordenadas oficiales de la Villa de San Diego de Ubaté (`lat: 5.3082, lng: -73.8169`).
  - Botón de recentrado GPS en tiempo real para sincronización inmediata del mapa con el sensor del dispositivo.
  - Catálogo de destinos y acopios clave en Ubaté en `AppConstants.UbateLocations`: Parque Principal (Basílica del Santo Cristo), Hospital El Salvador, Terminal de Transportes, Plaza de Mercado y Sede Universitaria.

### 🚕 Flota Exclusiva de Taxis Amarillos y Rol Conductor Diferenciado
- **Eliminación de Selección de Color y Flota Amarilla Oficial:**
  - En Colombia el servicio público individual es exclusivamente amarillo; se eliminó el campo de color en registro y se fijó reglamentariamente como `'Amarillo Taxi Oficial'`.
  - Incorporación de campos formales de servicio público: Empresa / Cooperativa de Taxi (e.g., Cootransubaté) y Número de Móvil Interno (e.g., Móvil 015).
- **Cockpit Operativo para Conductores:**
  - Encabezado de Turno Operativo con conmutador en tiempo real: `EN TURNO • DISPONIBLE` (Verde) vs `FUERA DE TURNO` (Gris oscuro).
  - Barra superior de identificación del taxi oficial con placa, empresa y número móvil.
  - Chips interactivos de Zonas de Acopio Oficiales en Ubaté para centrado y monitoreo rápido de demanda.
  - Modales de consulta rápida para el conductor: Tarifario Municipal Oficial y Central de Radio / Asistencia Vial y de Emergencia Ubaté.

### 👥 Experiencia Enriquecida para Pasajeros
- **Apartados de Interés Municipal:**
  - Carrusel horizontal de accesos rápidos a destinos emblemáticos de Ubaté para solicitud de viaje con un solo toque.
  - Modal interactivo de **Tarifas Oficiales Ubaté** (Mínima urbana $6.000 COP, recargo nocturno/festivo $1.500 COP, puerta a puerta $7.000 COP).
  - Modal interactivo de **Seguridad y Asistencia SOS Ubaté** con enlaces de llamada a Policía Estación Ubaté (123 / cuadrante), Hospital El Salvador (urgencias) y Bomberos (119).

### 📸 Selector Exclusivo de Foto de Perfil
- **Desacoplamiento de Foto vs Edición de Datos Personales:**
  - Corrección de la acción al presionar la foto del usuario: ya no abre el formulario de edición de datos.
  - Nuevo modal inferior `_showPhotoPickerOptions` con opciones de: Tomar Foto con Cámara, Cargar de la Galería, Vincular Enlace Web y Eliminar Foto.
  - La edición de datos textuales (nombre y teléfono) queda reservada de manera explícita para el botón "Editar Datos Personales" y el icono de la barra superior.

### ⚖️ Cumplimiento Legal y Normativo (Habeas Data)
- **Registro con Validación Robusta y Marco Regulatorio:**
  - Confirmación obligatoria de contraseña con validación de coincidencia exacta.
  - Selección de tipo de documento (Cédula de Ciudadanía, Cédula de Extranjería, PPT) y campo de número de documento.
  - Casilla de verificación obligatoria de aceptación de Política de Tratamiento de Datos Personales (Ley Estatutaria 1581 de 2012 de la República de Colombia).
  - Modal interactivo con los términos legales completos de Habeas Data previo al registro.

### 🏢 Erradicación de Referencias Académicas
- Eliminación de todas las menciones a "proyecto de grado", "sustentación", "PGC 8" o "universidad" en pantallas de perfil, gestión de documentos y módulos de usuario, consolidando un aplicativo con imagen 100% profesional, comercial y de calidad de producción.

---

## [1.0.0] - 2026-09-17

### 🚀 Añadido (Added)
- **Flujo Obligatorio de Verificación de Correo Electrónico:**
  - `VerificarCorreoView` con temporizador de enfriamiento (*cooldown*) de 60 segundos para reenvío de correo y validación en tiempo real.
  - Guardias de navegación en `app_router.dart` para impedir que usuarios sin correo verificado accedan a los paneles operativos de pasajero o conductor.
  - Métodos `checkEmailVerified()`, `sendEmailVerification()`, y `isEmailVerified` en `AuthRepository`, `AuthRepositoryImpl`, `FirebaseAuthDataSource` y `AuthViewModel`.
- **Estandarización de Moneda en Pesos Colombianos (COP):**
  - Módulo centralizado `lib/core/utils/formato_moneda.dart` (`FormatoMoneda.aCop()`), con formateo regional `es_CO` sin decimales y separador de miles.
  - Inicialización regional en `main.dart` con `initializeDateFormatting('es_CO')`.
  - Actualización de constantes tarifarias en `AppConstants` y `TarifaService` ajustadas al municipio de Ubaté: Tarifa base ($3.000 COP), Km ($1.200 COP), Minuto ($200 COP), Carrera mínima urbana ($6.000 COP) y redondeo a la centena más cercana.
- **Módulos Secundarios de Respaldo Académico:**
  - `DetalleViajeView`: Consulta de viaje individual, desglose detallado de tarifa en COP, trazabilidad de ruta origen/destino y conductor asignado.
  - `CalificarViajeView`: Calificación de 1 a 5 estrellas con etiquetas rápidas de retroalimentación contextualizada en Ubaté y comentarios libres hacia Firestore.
  - `GestionDocumentosView`: Panel de control de documentos obligatorios del conductor (SOAT, Revisión Tecnomecánica, Licencia C1, Tarjeta de Operación) conforme al Decreto 1079 de 2015.
  - Modal de edición de perfil (Nombre y Teléfono) en `PerfilPasajeroView` y `PerfilConductorView`.
  - Estados vacíos ilustrados y botón de acción en `HistorialViajesView` e `HistorialConductorView`.
- **Colección de Pruebas de Conexión en Postman:**
  - `postman/DriveMe.postman_environment.json`: Variables de entorno para el proyecto `driveme-627a0`.
  - `postman/DriveMe.postman_collection.json`: 8 endpoints automatizados con aserciones de prueba que demuestran integración real con Firebase Auth, Firestore y Realtime Database.
  - `postman/README.md`: Instrucciones paso a paso para importación y ejecución por interfaz gráfica o consola vía Newman.
- **Pruebas Unitarias Automatizadas:**
  - `test/features/auth/auth_viewmodel_test.dart`: 9 casos de prueba exhaustivos con *Fakes* desacoplados para ciclo de vida de sesión, registro, validación de correo y edición de perfil.
  - Generación de reporte de cobertura en `coverage/lcov.info`.

### 🛡️ Seguridad (Security)
- **Reglas de Firestore Actualizadas (`firestore.rules`):**
  - Función de validación `correoVerificado()` requerida explícitamente para la creación de solicitudes de viaje (`rides` y `viajes`).
  - Soporte híbrido para colecciones existentes (`users`, `rides`) y esquemas en español (`usuarios`, `conductores`, `viajes`, `calificaciones`).
  - Validación de transiciones de estado de viajes (`transicionValida`) e inmutabilidad de tarifas tras la asignación.
- **Reglas de Realtime Database (`database.rules.json`):**
  - Restricción de lectura y escritura solo para sesiones autenticadas (`auth != null`).

### ⚡ Optimización y Rendimiento (Changed / Fixed)
- **Corrección de Memory Leaks y Crashes Asíncronos:**
  - Cancelación estricta de `StreamSubscription` en el ciclo de vida `dispose()` de todos los ViewModels.
  - Verificación de ciclo de vida con `if (!mounted)` tras llamadas asíncronas en callbacks de temporizadores (`solicitud_entrante_view.dart`) y geolocalización/enrutamiento (`request_ride_screen.dart`).
  - Límite de tiempo (*timeout*) de 15 segundos en peticiones de autenticación en `AuthRepositoryImpl` para evitar bloqueos indefinidos de la interfaz de usuario.
- **Configuración de Compilación para Release en Android:**
  - Ofuscación y optimización activadas en `android/app/build.gradle` (`minifyEnabled true`, `shrinkResources true`).
  - Reglas de ProGuard `android/app/proguard-rules.pro` para proteger Firebase, Google Maps y serializadores de reflexión.
  - `compileSdk` elevado a 35 para garantizar compatibilidad con versiones recientes de Android.
- **Erradicación de Códigos Hardcodeados USD:**
  - Reemplazo del 100% de literales `USD` y `toStringAsFixed(2)` en las 10 vistas de pasajero y conductor.
- **Cero Advertencias de Análisis Estático:**
  - `flutter analyze` y `dart analyze` reportan 0 errores y 0 advertencias en la totalidad del proyecto.
