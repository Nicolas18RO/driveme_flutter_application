# Documento de Optimizaciones y Mitigación de Fallos — DriveMe

**Proyecto de Grado:** DriveMe — Aplicación Móvil para Solicitud de Taxis en la Provincia de Ubaté  
**Programa:** Ingeniería de Sistemas, Universidad de Cundinamarca (Sede Ubaté)  
**Periodo:** PGC 8  
**Fecha:** Septiembre 2026  

---

## 1. Introducción
El presente documento consolida las acciones técnicas de diagnóstico, depuración y optimización de rendimiento aplicadas sobre el código base de la aplicación DriveMe. El objetivo primordial es garantizar la estabilidad operacional (cero crashes), optimizar los tiempos de respuesta y asegurar la eficiencia en el uso de memoria y red antes de las pruebas de sustentación académica.

---

## 2. Diagnóstico de Causas de Crash y Mitigaciones Aplicadas

### 2.1. Desmontaje Asíncrono de Widgets (`unmounted setState()`)
* **Problema:** En widgets dependientes de eventos de temporizador (`Timer.periodic`) y geolocalización asíncrona (`Geolocator`), las llamadas a `setState()` continuaban ejecutándose tras el descarte de la vista (`dispose()`), generando excepciones del tipo `setState() called after dispose()`.
* **Ubicación:** 
  - `lib/features/conductor/view/solicitud_entrante_view.dart` (cuenta regresiva de solicitud de 15 segundos).
  - `lib/View/request_ride_screen.dart` (detección GPS y cálculo de ruta).
* **Solución:** Inclusión de comprobaciones tempranas `if (!mounted) { timer.cancel(); return; }` antes de cualquier llamada a `setState()` o mutación de estado.
* **Verificación:** Pruebas de navegación saliendo de la pantalla durante la cuenta regresiva y durante la consulta de geolocalización sin reportes de excepción en Logcat/DevTools.

### 2.2. Fugas de Memoria en Suscripciones a Streams de Firebase
* **Problema:** Múltiples `StreamSubscription` activos en tiempo real hacia Firestore y Realtime Database (ubicación en vivo, viajes activos y solicitudes entrantes) que, si no se cancelan, saturan el bus de eventos y mantienen retenidos los ViewModels en memoria.
* **Ubicación:** 
  - `lib/features/pasajero/viewmodel/viaje_en_curso_viewmodel.dart` (`_rideSubscription`, `_driverSubscription`).
  - `lib/features/pasajero/viewmodel/home_pasajero_viewmodel.dart` (`_locationSubscription`, `_activeRideSubscription`).
  - `lib/features/conductor/viewmodel/home_conductor_viewmodel.dart` (`_requestsSubscription`, `_locationSubscription`, `_activeRideSubscription`).
  - `lib/features/conductor/viewmodel/viaje_activo_viewmodel.dart` (`_rideSubscription`, `_locationSubscription`).
  - `lib/features/auth/viewmodel/auth_viewmodel.dart` (`_authSubscription`).
* **Solución:** Implementación y auditoría sistemática del método `dispose()` en cada ViewModel con llamadas explícitas a `?.cancel()` sobre todas las instancias de `StreamSubscription`.
* **Verificación:** Monitoreo del ciclo de vida del árbol de dependencias comprobando liberación de instancias en `GetIt` y recolector de basura de Dart.

### 2.3. Bloqueos Indefinidos por Falta de Tiempos de Espera (Timeouts de Red)
* **Problema:** Las peticiones a Firebase Auth (`createUserWithEmailAndPassword`) y Cloud Firestore (`saveUser`) se ejecutaban sin un temporizador límite. Si el dispositivo perdía conectividad o Firebase requería validación de integridad, el estado de carga (`ViewState.loading`) quedaba congelado de por vida sin mostrar error al usuario.
* **Ubicación:** `lib/data/repositories/auth_repository_impl.dart`.
* **Solución:** Integración de `.timeout(const Duration(seconds: 15))` en las operaciones críticas, captura controlada de `TimeoutException` y notificación inmediata al usuario mediante el estado del ViewModel.
* **Verificación:** Simulación de latencia alta y pérdida de paquetes arrojando mensajes legibles y recuperables en pantalla en lugar de congelamiento de interfaz.

### 2.4. Residuos y Conflictos de Linter Estático
* **Problema:** Se identificaron 6 advertencias de análisis estático en componentes de interfaz y estilos (`file_names`, `prefer_const_constructors`, `camel_case_types`).
* **Ubicación:** `lib/Componets/ImageLoginOption.dart`, `MyButton.dart`, `MyTextField.dart`, `myTextField_Password.dart`, `lib/Style/background_style.dart`.
* **Solución:** Corrección de constructores `const` y directivas selectivas de linter.
* **Verificación:** Ejecución de `flutter analyze` reportando `No issues found!`.

---

## 3. Optimización del Empaquetado y Reducción del Tamaño de APK
* **Minificación y Ofuscación:** Se activaron las banderas `minifyEnabled true` y `shrinkResources true` en la variante de `release` de `android/app/build.gradle`.
* **Protección de Modelos con ProGuard:** Se generó el archivo `android/app/proguard-rules.pro` conservando los paquetes de `io.flutter.**`, `com.google.firebase.**` y las anotaciones de deserialización de Firestore para evitar que ProGuard elimine clases críticas durante la reducción de código.
