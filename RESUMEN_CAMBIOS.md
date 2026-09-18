# RESUMEN MAESTRO DEL PROYECTO DRIVEME — GUÍA TÉCNICA EXHAUSTIVA

> **Documento de Contexto y Arquitectura Global para Inteligencias Artificiales y Desarrolladores**  
> **Proyecto:** DriveMe — Sistema Móvil para Solicitud y Gestión de Transporte Público Individual  
> **Ámbito de Aplicación:** Municipio de Villa de San Diego de Ubaté, Cundinamarca, Colombia  
> **Entidad Académica:** Universidad de Cundinamarca — Extensión Ubaté (Ingeniería de Sistemas, PGC 8)  
> **Versión del Código:** `0.1.0` (Flutter SDK `^3.5.4` / Dart 3.x)  
> **Estado de Calidad:** `0 errores, 0 advertencias` en `dart analyze` | 17/17 pruebas unitarias aprobadas (100%)

---

## 📑 TABLA DE CONTENIDOS
1. [Propósito y Contexto del Proyecto](#1-propósito-y-contexto-del-proyecto)
2. [Arquitectura de Software y Patrones de Diseño](#2-arquitectura-de-software-y-patrones-de-diseño)
3. [Stack Tecnológico y Dependencias](#3-stack-tecnológico-y-dependencias)
4. [Esquema de Base de Datos y Reglas de Seguridad (Cloud Firestore)](#4-esquema-de-base-de-datos-y-reglas-de-seguridad-cloud-firestore)
5. [Árbol de Archivos y Enciclopedia Archivo por Archivo](#5-árbol-de-archivos-y-enciclopedia-archivo-por-archivo)
   - [5.1 Configuración Raíz y Servicios](#51-configuración-raíz-y-servicios)
   - [5.2 Núcleo y Utilidades (lib/core/)](#52-núcleo-y-utilidades-libcore)
   - [5.3 Capa de Dominio (lib/domain/)](#53-capa-de-dominio-libdomain)
   - [5.4 Capa de Datos (lib/data/)](#54-capa-de-datos-libdata)
   - [5.5 Módulo de Autenticación (lib/features/auth/)](#55-módulo-de-autenticación-libfeaturesauth)
   - [5.6 Módulo de Pasajero (lib/features/pasajero/)](#56-módulo-de-pasajero-libfeaturespasajero)
   - [5.7 Módulo de Conductor (lib/features/conductor/)](#57-módulo-de-conductor-libfeaturesconductor)
   - [5.8 Servicios del Dominio (lib/Services/)](#58-servicios-del-dominio-libservices)
   - [5.9 Módulos Prototipo / Coexistencia Legada](#59-módulos-prototipo--coexistencia-legada)
   - [5.10 Pruebas Automatizadas (test/)](#510-pruebas-automatizadas-test)
   - [5.11 Integración y Pruebas de API (postman/)](#511-integración-y-pruebas-de-api-postman)
   - [5.12 Configuración de Plataforma Nativa Android](#512-configuración-de-plataforma-nativa-android)
6. [Flujos Operativos y Ciclos de Vida (Workflows)](#6-flujos-operativos-y-ciclos-de-vida-workflows)
   - [6.1 Autenticación, Verificación y Control de Acceso](#61-autenticación-verificación-y-control-de-acceso)
   - [6.2 Solicitud, Ruteo OSRM y Cálculo de Tarifas COP](#62-solicitud-ruteo-osrm-y-cálculo-de-tarifas-cop)
   - [6.3 Despacho y Asignación de Conductores (Matching)](#63-despacho-y-asignación-de-conductores-matching)
   - [6.4 Ciclo de Vida del Viaje y Código PIN de Seguridad](#64-ciclo-de-vida-del-viaje-y-código-pin-de-seguridad)
   - [6.5 Doble Modalidad de Pruebas: 1 Solo Dispositivo vs. 2 Dispositivos Físicos](#65-doble-modalidad-de-pruebas-1-solo-dispositivo-vs-2-dispositivos-físicos)
   - [6.6 Contactos de Confianza y Compartir Carrera](#66-contactos-de-confianza-y-compartir-carrera)
   - [6.7 Panel de Documentos Legales del Conductor](#67-panel-de-documentos-legales-del-conductor)
7. [Fórmulas y Lógica de Negocio Central](#7-fórmulas-y-lógica-de-negocio-central)
8. [Instrucciones de Mantenimiento y Comandos Útiles](#8-instrucciones-de-mantenimiento-y-comandos-útiles)

---

## 1. Propósito y Contexto del Proyecto

**DriveMe** es una solución móvil integral desarrollada en Flutter para la solicitud, asignación, monitoreo y gestión del servicio de transporte público individual tipo taxi en el municipio de **Villa de San Diego de Ubaté (Cundinamarca, Colombia)**.

### Problemática Resuelta:
- **Informalidad y desorden en el despacho:** Tradicionalmente en Ubaté las carreras se solicitaban por llamada telefónica no trazable o esperando en esquinas sin certeza de tiempos ni asignación.
- **Falta de tarifas estandarizadas en moneda local:** La aplicación implementa tarifas reglamentadas en **Pesos Colombianos (COP)** adaptadas a las distancias urbanas de Ubaté (eliminando cobros arbitrarios).
- **Seguridad ciudadana deficiente:** Integra código PIN de seguridad de 4 dígitos para validar el abordaje, contactos de confianza y botón para compartir viaje en tiempo real vía WhatsApp/SMS.
- **Cumplimiento normativo del parque automotor:** Los conductores están asociados a empresas legalmente constituidas (como Cootransubaté) y la app provee un panel de control de documentos obligatorios (SOAT, Revisión Tecnomecánica, Licencia C1 y Tarjeta de Operación).

---

## 2. Arquitectura de Software y Patrones de Diseño

El proyecto está estructurado bajo **Clean Architecture** combinada con **MVVM (Model-View-ViewModel)** y programación reactiva mediante `Streams` de Dart y Firebase:

```
                  ┌─────────────────────────────────────┐
                  │          CAPA DE VISTAS             │
                  │   Widgets, Forms, Mapas, Diálogos   │
                  └──────────────────┬──────────────────┘
                                     │ Escucha cambios (notifyListeners)
                                     ▼
                  ┌─────────────────────────────────────┐
                  │       CAPA DE VIEWMODELS (MVVM)     │
                  │  BaseViewModel, ViewState, Streams  │
                  └──────────────────┬──────────────────┘
                                     │ Invoca Casos de Uso / Métodos
                                     ▼
                  ┌─────────────────────────────────────┐
                  │          CAPA DE DOMINIO            │
                  │   Entidades Puras y Repositorios    │
                  └──────────────────┬──────────────────┘
                                     │ Implementa interfaces
                                     ▼
                  ┌─────────────────────────────────────┐
                  │           CAPA DE DATOS             │
                  │  Modelos (fromMap/toMap) y DataSrc  │
                  └──────────────────┬──────────────────┘
                                     │ I/O Red / Nube
                                     ▼
                  ┌─────────────────────────────────────┐
                  │      FIREBASE & SERVICIOS REST      │
                  │ FirebaseAuth, Firestore, OSRM, GPS  │
                  └─────────────────────────────────────┘
```

### Principios Fundamentales:
1. **Separación de Responsabilidades:** Las entidades en `lib/domain/entities/` no dependen de ningún framework ni de Firebase. Son clases puras de Dart.
2. **Inversión de Dependencias (DIP):** Los ViewModels interactúan con contratos abstractos (`AuthRepository`, `UsuarioRepository`, `ViajeRepository`) definidos en el dominio.
3. **Inyector Centralizado con GetIt:** Todas las instancias (DataSources, Repositorios, Servicios) se resuelven mediante el inyector `getIt` en [lib/core/di/injector.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/core/di/injector.dart).
4. **Manejo Seguro de Errores con Result:** El tipo monádico `Result<T>` ([lib/core/utils/result.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/core/utils/result.dart)) evita excepciones descontroladas, retornando un `Failure` o el objeto `T`.
5. **Ciclo de Vida Reactivo sin Fugas (No Memory Leaks):** Todos los ViewModels extienden de `BaseViewModel` ([lib/core/utils/view_state.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/core/utils/view_state.dart)) y cancelan sus `StreamSubscription` explícitamente en el método `dispose()`.

---

## 3. Stack Tecnológico y Dependencias

Declaradas en [pubspec.yaml](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/pubspec.yaml):

| Paquete | Versión | Rol en la Aplicación |
| :--- | :--- | :--- |
| `flutter` | SDK (>=3.5.4) | Framework UI multiplataforma |
| `firebase_core` | `^3.12.1` | Inicialización del entorno Firebase |
| `firebase_auth` | `^5.5.1` | Autenticación (Email, Passwords, Tokens JWT) |
| `cloud_firestore` | `^5.6.5` | Base de datos NoSQL reactiva en la nube |
| `google_sign_in` | `^6.2.1` | Autenticación federada con Google Identity |
| `flutter_map` | `^7.0.2` | Visualización interactiva de mapas (OpenStreetMap) sin costo de API keys |
| `latlong2` | `^0.9.1` | Cálculos geoespaciales y coordenadas (LatLng) |
| `geolocator` | `^13.0.2` | Acceso a hardware GPS y stream de posición en vivo |
| `geocoding` | `^4.0.0` | Geocodificación inversa (coordenadas a direcciones físicas) |
| `http` | `^1.6.0` | Cliente HTTP para consumir rutas OSRM y endpoints externos |
| `provider` | `^6.1.5+1` | Inyección de estado y reactividad en el árbol de widgets |
| `go_router` | `^15.1.2` | Enrutamiento declarativo, parámetros de ruta y Route Guards |
| `get_it` | `^9.2.1` | Service Locator para inyección de dependencias |
| `intl` | `^0.19.0` | Formato monetario `es_CO` ($ COP) y fechas locales |
| `blur` | `^4.0.0` | Efectos visuales de desenfoque glassmorphism en diálogos |
| `mockito` (dev) | `^5.4.4` | Generación de mocks para pruebas unitarias automatizadas |
| `flutter_test` (dev) | SDK | Framework de pruebas de Flutter |

> **Nota sobre `geolocator_android`:** En `pubspec.yaml` se utiliza `dependency_overrides: geolocator_android: 4.6.1` para asegurar compatibilidad de compilación y permisos en Android 14/15 (API 34/35).

---

## 4. Esquema de Base de Datos y Reglas de Seguridad (Cloud Firestore)

La base de datos Cloud Firestore (`driveme-627a0`) organiza la información en colecciones principales:

### Colección: `users/{userId}`
Almacena la información de perfil tanto de Pasajeros como de Conductores:
```json
{
  "uid": "ID_DEL_USUARIO_EN_AUTH",
  "email": "juan.perez@correo.com",
  "displayName": "Juan Pérez",
  "telefono": "3101234567",
  "rol": "pasajero" | "conductor",
  "tipoDocumento": "CC" | "TI" | "CE",
  "numeroDocumento": "1002345678",
  "photoUrl": "https://...",
  "createdAt": "2026-09-18T10:00:00.000Z",
  "isOnline": false,
  "currentLat": 5.3082,
  "currentLng": -73.8169,
  "rating": 4.9,
  "totalRides": 15,
  "vehicleInfo": {
    "model": "Chevrolet Spark GT",
    "plate": "WDF-123",
    "color": "Amarillo Taxi Oficial",
    "empresa": "Cootransubaté",
    "movil": "042"
  }
}
```

### Subcolección: `users/{userId}/contactos/{contactoId}`
Contactos de emergencia y confianza del usuario:
```json
{
  "nombre": "María Pérez",
  "telefono": "3159876543",
  "parentesco": "Madre" | "Padre" | "Hermano(a)" | "Pareja" | "Amigo(a)",
  "fechaRegistro": "2026-09-18T10:00:00.000Z"
}
```

### Colección: `rides/{rideId}`
Documento que gobierna el ciclo de vida de un viaje:
```json
{
  "passengerId": "UID_PASAJERO",
  "passengerEmail": "pasajero@driveme.com",
  "passengerName": "Nicolás Rodríguez",
  "driverId": "UID_CONDUCTOR" | null,
  "driverEmail": "conductor@driveme.com" | null,
  "driverName": "Don Carlos Rodríguez (Taxi WDF-123)" | null,
  "originLat": 5.3082,
  "originLng": -73.8169,
  "originAddress": "Parque Principal, Carrera 7 # 6-40, Ubaté",
  "destLat": 5.3125,
  "destLng": -73.8198,
  "destAddress": "Hospital El Salvador de Ubaté",
  "distanceKm": 1.4,
  "durationMinutes": 6,
  "baseFare": 3000.0,
  "price": 6000.0,
  "status": "requested" | "accepted" | "on_the_way" | "in_progress" | "completed" | "cancelled",
  "codigoVerificacion": "4821",
  "currentNotifiedDriverId": "UID_CONDUCTOR_CANDIDATO",
  "candidateDriverIds": ["UID_1", "UID_2"],
  "routePoints": [
    {"lat": 5.3082, "lng": -73.8169},
    {"lat": 5.3090, "lng": -73.8175}
  ],
  "createdAt": "2026-09-18T10:15:00.000Z",
  "updatedAt": "2026-09-18T10:16:30.000Z",
  "rating": {
    "estrellas": 5.0,
    "comentario": "Excelente servicio, muy prudente al conducir.",
    "fecha": "2026-09-18T10:30:00.000Z"
  }
}
```

### Resumen de Reglas en [firestore.rules](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/firestore.rules):
- **Verificación de Correo Obligatoria:** La función `correoVerificado()` exige `request.auth.token.email_verified == true` para crear viajes en `rides` y `viajes`.
- **Privacidad de Contactos:** Subcolección `/users/{userId}/contactos/{contactoId}` sólo puede ser leída o modificada si `request.auth.uid == userId`.
- **Protección Conductor Demo:** Permite escritura al usuario de pruebas piloto `conductor_demo_ubate`.
- **Máquina de Estados:** Función `transicionValida(desde, hasta)` impide saltos arbitrarios de estado en viajes.

---

## 5. Árbol de Archivos y Enciclopedia Archivo por Archivo

A continuación se detalla cada componente del proyecto clasificado según su capa arquitectónica:

### 5.1 Configuración Raíz y Servicios

#### [lib/main.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/main.dart)
- **Propósito:** Punto de entrada de la aplicación.
- **Acciones:**
  1. Ejecuta `WidgetsFlutterBinding.ensureInitialized()`.
  2. Inicializa la localización de fechas y números para Colombia mediante `initializeDateFormatting('es_CO', null)` y fija `Intl.defaultLocale = 'es_CO'`.
  3. Inicializa Firebase (`Firebase.initializeApp`) con `DefaultFirebaseOptions.currentPlatform`.
  4. Ejecuta `setupLocator()` para registrar todas las dependencias en GetIt.
  5. Envuelve la aplicación en un `MultiProvider` proveyendo `AuthViewModel` a nivel global y arranca `DriveMeApp`.

#### [lib/firebase_options.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/firebase_options.dart)
- **Propósito:** Credenciales y configuración del proyecto Firebase `driveme-627a0` generadas por FlutterFire CLI para Android, iOS, Web y macOS.

#### [lib/app/app.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/app/app.dart)
- **Propósito:** Widget raíz `DriveMeApp` (`StatefulWidget`).
- **Acciones:** Crea el `GoRouter` vinculando el `AuthViewModel` y configura `MaterialApp.router` con `AppTheme.lightTheme`, título 'DriveMe' y la clave de mensajería `NotificationService.messengerKey`.

#### [lib/app/router/app_router.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/app/router/app_router.dart)
- **Propósito:** Sistema de enrutamiento declarativo centralizado con `GoRouter`.
- **Características Clave:**
  - `refreshListenable: authViewModel`: Reacciona automáticamente ante cualquier cambio de estado en la sesión del usuario.
  - **Guard 1 (Autenticación):** Si no está autenticado, bloquea cualquier ruta privada y redirige a `/select-role`.
  - **Guard 2 (Verificación de Correo):** Si está autenticado pero su correo no está verificado (`isEmailVerified == false`), lo redirige obligatoriamente a `/verificar-correo`.
  - **Guard 3 (Anti-Auth):** Si ya está autenticado y verificado y visita `/login`, `/register`, `/select-role` o `/verificar-correo`, lo dirige a su respectivo home (`/pasajero/home` o `/conductor/home`).
  - **Guard 4 (Separación de Roles):** Un pasajero no puede ingresar a rutas que inicien con `/conductor/*` (se le redirige a `/pasajero/home`), y un conductor no puede ingresar a rutas `/pasajero/*` (se le redirige a `/conductor/home`).

#### [lib/app/theme/app_theme.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/app/theme/app_theme.dart)
- **Propósito:** Estilo visual unificado.
- **Paleta:** Primario Deep Indigo (`0xFF4338CA`), Secundario Amber (`0xFFF59E0B`), Fondo Surface (`0xFFF9FAFB`), botones redondeados (14px) y soporte Material 3.

---

### 5.2 Núcleo y Utilidades (lib/core/)

#### [lib/core/constants/app_constants.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/core/constants/app_constants.dart)
- **Propósito:** Constantes globales del negocio.
- **Contenido:**
  - Nombres de colecciones Firestore: `users`, `rides`.
  - Roles: `pasajero`, `conductor`.
  - Estados del viaje: `requested`, `accepted`, `on_the_way`, `in_progress`, `completed`, `cancelled`.
  - **Tarifas de Ubaté:** `baseFare = 3000.0` COP, `perKmFare = 1200.0` COP, `perMinuteFare = 200.0` COP, `minimumFare = 6000.0` COP.
  - Coordenadas geográficas del centro de Ubaté: `Lat: 5.3082`, `Lng: -73.8169`.
  - Clase `UbatePlace` y catálogo de sitios clave en `UbateLocations`:
    1. *Parque Principal (Basílica del Santo Cristo)*
    2. *Hospital El Salvador de Ubaté*
    3. *Terminal de Transportes de Ubaté*
    4. *Plaza de Mercado de Ubaté*
    5. *Universidad de Cundinamarca (Sede Ubaté)*

#### [lib/core/di/injector.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/core/di/injector.dart)
- **Propósito:** Contenedor de Inyección de Dependencias mediante `GetIt.instance`.
- **Registros:**
  - `FirebaseAuthDataSource` y `FirestoreDataSource`.
  - `AuthRepositoryImpl` -> `AuthRepository`.
  - `UsuarioRepositoryImpl` -> `UsuarioRepository`.
  - `ViajeRepositoryImpl` -> `ViajeRepository`.
  - `LocationService`, `TarifaService`, `NotificationService`, `MatchingService` y `RealtimeService`.

#### [lib/core/errors/failures.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/core/errors/failures.dart)
- **Propósito:** Jerarquía fuertemente tipada de fallos de dominio:
  - `ServerFailure`, `AuthFailure`, `LocationFailure`, `PermissionFailure`, `NetworkFailure`, `NotFoundFailure`.

#### [lib/core/utils/formato_moneda.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/core/utils/formato_moneda.dart)
- **Propósito:** Formateador estandarizado de moneda colombiana.
- **Métodos:**
  - `aCop(num? valor)`: Retorna formato limpio sin decimales (ej. `$ 8.500`).
  - `aCopConSufijo(num? valor)`: Retorna formato con sufijo (ej. `$ 8.500 COP`).

#### [lib/core/utils/result.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/core/utils/result.dart)
- **Propósito:** Monad funcional `Result<T>` con constructores `Result.success(T)` y `Result.failure(Failure)`. Incluye métodos de plegado funcional `.fold()` y bifurcación `.when()`.

#### [lib/core/utils/view_state.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/core/utils/view_state.dart)
- **Propósito:** Clase abstracta `BaseViewModel` con máquina de estados de interfaz: `idle`, `loading`, `success`, `error`. Facilita métodos auxiliares `setLoading()`, `setSuccess()`, `setError(msg)` y `setIdle()`.

#### [lib/core/widgets/base_map_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/core/widgets/base_map_view.dart)
- **Propósito:** Componente reutilizable de mapa basado en `flutter_map` y teselas de `OpenStreetMap`.
- **Características:** Renderiza polilíneas de ruta calculadas por OSRM, marcador de origen (azul), marcador de destino (rojo), icono de taxi para el conductor y botón flotante de recentrado dinámico.

#### [lib/core/widgets/custom_button.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/core/widgets/custom_button.dart)
- **Propósito:** Botón principal con diseño responsivo, soporte nativo de indicador de carga `CircularProgressIndicator`, bordes curvados e iconos opcionales.

#### [lib/core/widgets/custom_text_field.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/core/widgets/custom_text_field.dart)
- **Propósito:** Campo de texto estilizado con prefijo de iconos, soporte para visualización u ocultamiento de contraseñas (`obscureText`), validaciones y bordes adaptables.

---

### 5.3 Capa de Dominio (lib/domain/)

#### Entidades:
- [lib/domain/entities/usuario.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/domain/entities/usuario.dart): Entidad base con `uid`, `email`, `displayName`, `telefono`, `role` (`UserRole.pasajero`, `UserRole.conductor`), `createdAt`, `tipoDocumento`, `numeroDocumento`, `photoUrl` y método inmutable `copyWith`.
- [lib/domain/entities/pasajero.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/domain/entities/pasajero.dart): Extiende de `Usuario`. Agrega `rating` (por defecto 5.0) y `totalRides` (contador de viajes).
- [lib/domain/entities/conductor.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/domain/entities/conductor.dart): Extiende de `Usuario`. Agrega `isOnline`, `currentLat`, `currentLng`, `vehicleModel`, `vehiclePlate`, `vehicleColor`, `empresaTaxi`, `numeroMovil`, `rating` y `totalRides`.
- [lib/domain/entities/viaje.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/domain/entities/viaje.dart): Entidad del viaje con enumeración `RideStatus` (`requested`, `accepted`, `onTheWay`, `inProgress`, `completed`, `cancelled`), coordenadas de origen/destino, tarifa, lista de puntos de ruta, conductor asignado, `codigoVerificacion` (PIN de 4 dígitos) y objeto `Calificacion`.
- [lib/domain/entities/contacto.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/domain/entities/contacto.dart): Entidad del contacto de confianza con `id`, `nombre`, `telefono`, `parentesco` y `fechaRegistro`.
- [lib/domain/entities/ubicacion.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/domain/entities/ubicacion.dart): Coordenadas `latitude`, `longitude`, `address` y `reference`.
- [lib/domain/entities/tarifa.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/domain/entities/tarifa.dart): Desglose financiero del viaje: `precioTotal`, `distanciaKm`, `duracionMinutos`, `tarifaBase`.
- [lib/domain/entities/calificacion.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/domain/entities/calificacion.dart): Datos de retroalimentación: `viajeId`, `estrellas` (1.0 a 5.0), `comentario`, `fecha`.

#### Interfaces de Repositorio:
- [lib/domain/repositories/auth_repository.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/domain/repositories/auth_repository.dart): Contrato para autenticación, registro, cierre de sesión, recuperación de contraseña, Google Sign-In y verificación de email.
- [lib/domain/repositories/usuario_repository.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/domain/repositories/usuario_repository.dart): Contrato para gestión de perfiles, actualización de coordenadas GPS, estado en línea y CRUD de contactos de confianza.
- [lib/domain/repositories/viaje_repository.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/domain/repositories/viaje_repository.dart): Contrato para creación de viajes, streams de solicitudes, transiciones de estado, historial, calificaciones y simulación de conductor en modo piloto.

---

### 5.4 Capa de Datos (lib/data/)

#### DataSources:
- [lib/data/datasources/firebase_auth_datasource.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/data/datasources/firebase_auth_datasource.dart): Envoltura directa sobre el SDK de Firebase Auth y GoogleSignIn. Realiza operaciones de login, creación de usuarios, envío de correo de verificación (`sendEmailVerification`), recarga de sesión (`reloadUser`) y reseteo de clave (`sendPasswordResetEmail`).
- [lib/data/datasources/firestore_datasource.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/data/datasources/firestore_datasource.dart): Envoltura de Cloud Firestore. Gestiona las colecciones `users` y `rides`, actualiza coordenadas de conductores en vivo, consulta conductores disponibles dentro de Ubaté, gestiona la subcolección `contactos` y ejecuta la simulación de aceptación para pruebas en un solo dispositivo.

#### Modelos de Datos (Serialización):
- [lib/data/models/usuario_model.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/data/models/usuario_model.dart): Serializa/deserializa usuarios hacia/desde Firestore. Mapea `vehicleInfo`, rol, y campos de identificación `tipoDocumento` y `numeroDocumento`. Convierte limpiamente a `Pasajero` o `Conductor`.
- [lib/data/models/viaje_model.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/data/models/viaje_model.dart): Mapea campos del viaje como origen, destino, tarifa, puntos de polilínea (`routePoints`), candidatos y `codigoVerificacion`.
- [lib/data/models/contacto_model.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/data/models/contacto_model.dart): Mapea los contactos de confianza.
- [lib/data/models/tarifa_model.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/data/models/tarifa_model.dart): Mapea costos y distancias.
- [lib/data/models/ubicacion_model.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/data/models/ubicacion_model.dart): Mapea lat/lng y dirección.
- [lib/data/models/calificacion_model.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/data/models/calificacion_model.dart): Mapea estrellas y comentario.

#### Implementaciones de Repositorio:
- [lib/data/repositories/auth_repository_impl.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/data/repositories/auth_repository_impl.dart): Implementa `AuthRepository`. Aplica timeouts de seguridad de 15 segundos en llamadas de red, almacena en caché el usuario actual, mapea mensajes de excepción de Firebase a español amigable, soporta Google Sign-In con auto-creación del perfil en Firestore y despacha correos de verificación.
- [lib/data/repositories/usuario_repository_impl.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/data/repositories/usuario_repository_impl.dart): Implementa `UsuarioRepository`. Maneja perfiles, actualización de ubicación y operaciones de subcolección de contactos.
- [lib/data/repositories/viaje_repository_impl.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/data/repositories/viaje_repository_impl.dart): Implementa `ViajeRepository`. Transforma flujos de Firestore en streams de entidades de dominio puras, procesa aceptación y cancelación de viajes, historial y simulación de conductor demo.

---

### 5.5 Módulo de Autenticación (lib/features/auth/)

- [lib/features/auth/viewmodel/auth_viewmodel.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/auth/viewmodel/auth_viewmodel.dart):
  - ViewModel central de autenticación registrado como `ChangeNotifier` en `main.dart`.
  - Mantiene el rol activo, escucha cambios con `authStateChanges()`, expone `isAuthenticated`, `isEmailVerified`, `isPasajero`, `isConductor`.
  - Ejecuta login con correo, login con Google, registro completo (incluyendo datos de taxi y documentos si es conductor), reseteo de clave y actualización de perfil.
- [lib/features/auth/view/select_role_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/auth/view/select_role_view.dart):
  - Pantalla inicial con selección interactiva de rol: **Pasajero** o **Conductor de Taxi**.
  - Opciones claras: "Iniciar Sesión con Correo", "Crear Cuenta con Correo" y botón directo "Continuar con Google".
- [lib/features/auth/view/login_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/auth/view/login_view.dart):
  - Formulario de acceso con correo y contraseña.
  - Enlace modal inferior (BottomSheet) para "¿Olvidaste tu contraseña?" que valida el formato y envía el email de recuperación vía Firebase.
  - Acceso directo con Google Sign-In.
- [lib/features/auth/view/register_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/auth/view/register_view.dart):
  - Formulario dinámico según el rol seleccionado.
  - Si es **Pasajero**: Nombre, Correo, Teléfono, Tipo de Documento (CC, TI, CE), Número de Documento y Contraseña.
  - Si es **Conductor**: Agrega campos normativos del vehículo: Modelo, Placa (ej. `WDF-123`), Empresa de Taxis afiliada (ej. `Cootransubaté`) y Número de Móvil.
- [lib/features/auth/view/verificar_correo_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/auth/view/verificar_correo_view.dart):
  - Pantalla protectora (Route Guard) para usuarios con correo pendiente de validación.
  - Muestra animación ilustrativa, botón para reenviar correo con temporizador de enfriamiento (*cooldown*) de 60 segundos para evitar abusos a la API, y botón "Ya verifiqué mi correo" que recarga la sesión (`reload()`) y refresca la navegación automáticamente.

---

### 5.6 Módulo de Pasajero (lib/features/pasajero/)

#### ViewModels:
- [lib/features/pasajero/viewmodel/home_pasajero_viewmodel.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/viewmodel/home_pasajero_viewmodel.dart): Obtiene la posición GPS actual del pasajero, escucha actualizaciones de movimiento y monitorea si el usuario tiene un viaje activo en curso para mostrar una alerta interactiva de retorno.
- [lib/features/pasajero/viewmodel/solicitar_viaje_viewmodel.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/viewmodel/solicitar_viaje_viewmodel.dart):
  - Gestiona el origen, destino y tipo de vehículo seleccionado (Estándar, Confort, Van).
  - Consulta la ruta por calles en OSRM y traza la polilínea.
  - Calcula la tarifa en COP según las reglas de Ubaté mediante `TarifaService`.
  - Genera automáticamente un **código PIN de 4 dígitos** (ej. `3841`) al crear la solicitud y dispara el servicio de matching.
- [lib/features/pasajero/viewmodel/viaje_en_curso_viewmodel.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/viewmodel/viaje_en_curso_viewmodel.dart):
  - Escucha el documento del viaje en tiempo real.
  - Escucha la ubicación GPS transmitida por el conductor asignado.
  - En modo piloto con `conductor_demo_ubate`, inyecta en memoria la información del taxi de prueba Don Carlos Rodríguez (`WDF-123`).
  - Procesa la cancelación o la calificación del viaje.
- [lib/features/pasajero/viewmodel/historial_viewmodel.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/viewmodel/historial_viewmodel.dart): Carga la lista histórica de viajes completados y cancelados del pasajero o conductor desde Firestore.

#### Vistas:
- [lib/features/pasajero/view/home_pasajero_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/view/home_pasajero_view.dart): Pantalla principal con mapa de Ubaté, barra de búsqueda de destino, accesos rápidos a lugares clave (Basílica, Hospital, Terminal, Plaza de Mercado, Universidad) y menú lateral (Drawer) hacia perfil, historial y contactos de confianza.
- [lib/features/pasajero/view/solicitar_viaje_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/view/solicitar_viaje_view.dart): Panel interactivo de solicitud donde el usuario selecciona origen y destino en el mapa, visualiza la polilínea calculada por OSRM, el desglose de tarifa en COP y presiona "Solicitar Taxi".
- [lib/features/pasajero/view/buscando_conductor_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/view/buscando_conductor_view.dart):
  - Animación de radar pulsante mientras el matching contacta conductores cercanos.
  - Botón **"Simular Conductor Acepta (Piloto 1 Disp.)"** para pruebas en un solo teléfono.
  - Redirección reactiva automática a `ViajeEnCursoView` apenas el estado cambia a `accepted`.
- [lib/features/pasajero/view/viaje_en_curso_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/view/viaje_en_curso_view.dart):
  - Muestra el vehículo del conductor desplazándose en tiempo real hacia el pasajero.
  - **Tarjeta de Seguridad con Código PIN de 4 dígitos** en tamaño grande con instrucción para el abordaje.
  - Botón **"Compartir Viaje"**: copia al portapapeles todos los datos de la carrera (conductor, placas, origen, destino y PIN) para compartir por WhatsApp.
  - Tarjeta de información del conductor: Nombre, teléfono, modelo, placa amarilla oficial y empresa.
  - **Barra flotante de simulación piloto**: Permite transicionar de fase (`on_the_way` -> `in_progress` -> `completed`) para demostraciones autónomas.
- [lib/features/pasajero/view/resumen_viaje_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/view/resumen_viaje_view.dart): Resumen final con valor total cobrado en COP, distancia recorrida, duración y botón para calificar.
- [lib/features/pasajero/view/calificar_viaje_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/view/calificar_viaje_view.dart): Sistema de calificación de 1 a 5 estrellas con etiquetas semánticas y campo de comentarios que actualiza el documento del viaje en Firestore.
- [lib/features/pasajero/view/perfil_pasajero_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/view/perfil_pasajero_view.dart): Visualización y edición en tiempo real de Nombre, Teléfono, Tipo y Número de Documento (CC/TI/CE), insignia de correo verificado y acceso a contactos.
- [lib/features/pasajero/view/gestion_contactos_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/view/gestion_contactos_view.dart): CRUD completo de contactos de confianza (Nombre, Teléfono y Parentesco) conectado a la subcolección de Firestore.
- [lib/features/pasajero/view/historial_viajes_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/view/historial_viajes_view.dart): Lista detallada de carreras anteriores con estados vacíos ilustrados.
- [lib/features/pasajero/view/detalle_viaje_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/pasajero/view/detalle_viaje_view.dart): Consulta pormenorizada de una carrera específica seleccionada del historial.

---

### 5.7 Módulo de Conductor (lib/features/conductor/)

#### ViewModels:
- [lib/features/conductor/viewmodel/home_conductor_viewmodel.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/conductor/viewmodel/home_conductor_viewmodel.dart):
  - Controla el interruptor de disponibilidad (*Online / Offline*).
  - Al estar online, activa un stream de GPS que actualiza periódicamente `currentLat` y `currentLng` en Firestore.
  - Escucha solicitudes entrantes en tiempo real mediante `streamSolicitudesParaConductor`.
  - Permite aceptar o rechazar solicitudes de carrera.
- [lib/features/conductor/viewmodel/viaje_activo_viewmodel.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/conductor/viewmodel/viaje_activo_viewmodel.dart):
  - Monitorea el viaje aceptado por el taxista.
  - Emite la ubicación del vehículo en movimiento hacia Firestore.
  - Permite avanzar los estados del viaje (`accepted` -> `on_the_way` -> `in_progress` -> `completed`).
- [lib/features/conductor/viewmodel/ganancias_viewmodel.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/conductor/viewmodel/ganancias_viewmodel.dart):
  - Calcula las ganancias acumuladas en COP filtrando los viajes completados del conductor.
  - Expone el total recaudado, el número de carreras y el promedio por carrera.

#### Vistas:
- [lib/features/conductor/view/home_conductor_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/conductor/view/home_conductor_view.dart): Pantalla principal del taxista con conmutador de estado en línea, mapa en vivo y diálogo emergente de solicitud entrante.
- [lib/features/conductor/view/solicitud_entrante_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/conductor/view/solicitud_entrante_view.dart): Notificación flotante con origen, destino, valor en COP, distancia estimada y botones de aceptar/rechazar.
- [lib/features/conductor/view/viaje_activo_conductor_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/conductor/view/viaje_activo_conductor_view.dart):
  - Cabina de navegación del conductor durante el servicio.
  - Botón de llamada al pasajero.
  - **Validación de Código PIN:** Cuando el conductor presiona *"Pasajero a bordo (Iniciar Viaje)"*, el sistema despliega un diálogo solicitando el PIN de 4 dígitos que posee el pasajero para verificar su identidad antes de arrancar.
- [lib/features/conductor/view/resumen_ganancias_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/conductor/view/resumen_ganancias_view.dart): Panel financiero del taxista con tarjetas de saldo acumulado, carreras terminadas y desglose de tarifas en COP.
- [lib/features/conductor/view/gestion_documentos_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/conductor/view/gestion_documentos_view.dart): Panel de control del marco legal colombiano para taxis: SOAT, Revisión Tecnomecánica, Licencia de Conducción C1 y Tarjeta de Operación de la empresa de transportes de Ubaté.
- [lib/features/conductor/view/perfil_conductor_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/conductor/view/perfil_conductor_view.dart): Edición de datos personales, cédula (CC/TI/CE), datos del taxi (Placa, Empresa, Móvil) y calificación promedio recibida.
- [lib/features/conductor/view/historial_conductor_view.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/features/conductor/view/historial_conductor_view.dart): Historial de carreras realizadas por el conductor con montos en COP.

---

### 5.8 Servicios del Dominio (lib/Services/)

- [lib/Services/tarifa_service.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/Services/tarifa_service.dart): Motor de cálculo de precios. Aplica fórmula polinómica sobre distancia y tiempo, multiplica por recargo (*surge*) y redondea el resultado a la centena más cercana en COP (ej. $6.400, $7.500) garantizando la carrera mínima de Ubaté ($6.000).
- [lib/Services/location_service.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/Services/location_service.dart): Servicio de geoposicionamiento: solicitud de permisos GPS, obtención de ubicación actual, geocodificación inversa hacia dirección en texto y cálculo de distancia geodésica mediante fórmula de Haversine.
- [lib/Services/routing_service.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/Services/routing_service.dart): Conexión con el API público de OSRM (*Open Source Routing Machine*) para obtener polilíneas por la malla vial urbana con fallback automático a Haversine en caso de desconexión.
- [lib/Services/matching_service.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/Services/matching_service.dart): Algoritmo de despacho que encuentra conductores en línea dentro de un radio de 10 km alrededor del origen en Ubaté, los ordena de menor a mayor distancia y notifica secuencialmente al más cercano.
- [lib/Services/realtime_service.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/Services/realtime_service.dart): Fachada de streams reactivos para escuchar cambios en el viaje y en las coordenadas del conductor asignado.
- [lib/Services/notification_service.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/lib/Services/notification_service.dart): Sistema de alertas globales mediante `ScaffoldMessengerState` flotante para notificaciones de viajes y mensajes de estado.

---

### 5.9 Módulos Prototipo / Coexistencia Legada

En el proyecto coexisten archivos de la versión prototipo inicial (organizados en `lib/View/`, `lib/ViewModels/`, `lib/Models/`, `lib/Componets/` y `lib/Style/`). Fueron conservados como respaldo histórico y trazabilidad metodológica de la evolución del software hacia Clean Architecture:
- `lib/Models/ride_model.dart` y `user_model.dart`: Modelos iniciales monolíticos.
- `lib/Services/auth_service.dart`, `ride_service.dart` y `user_service.dart`: Servicios iniciales directos contra Firebase.
- `lib/ViewModels/auth_view_model.dart`: ViewModel inicial anterior a la capa de dominio.
- `lib/View/*`: Pantallas iniciales (`driver_home_screen.dart`, `request_ride_screen.dart`, `user_home_screen.dart`, etc.).
- `lib/Componets/*`: Widgets atómicos primitivos (`MyButton.dart`, `MyTextField.dart`, etc.).

> **Aclaración para la IA:** El punto de entrada oficial `lib/main.dart` y el router `lib/app/router/app_router.dart` ejecutan **únicamente** la arquitectura limpia MVVM ubicada en `lib/features/`, `lib/domain/`, `lib/data/` y `lib/core/`.

---

### 5.10 Pruebas Automatizadas (test/)

La suite de pruebas unitarias utiliza `package:flutter_test` y `mockito`:
- [test/features/auth/auth_viewmodel_test.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/test/features/auth/auth_viewmodel_test.dart): 12 pruebas unitarias que cubren:
  - Inicialización con estado idle y rol pasajero.
  - Conmutación de roles (`setRole`).
  - Login exitoso y login fallido con mensaje de error.
  - Registro de usuarios en Firebase y guardado en Firestore.
  - Cierre de sesión y limpieza de caché.
  - Envío y cooldown de verificación de correo.
  - Solicitud de recuperación de contraseña olvidada.
  - Flujo de inicio de sesión con Google.
- [test/features/pasajero/solicitar_viaje_viewmodel_test.dart](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/test/features/pasajero/solicitar_viaje_viewmodel_test.dart): 5 pruebas unitarias que cubren:
  - Asignación de origen y destino.
  - Cálculo automático de tarifa en COP.
  - Selección de tipos de vehículo (Estándar, Confort, Van) y aplicación de factores multiplicadores.
  - Creación del viaje en Firestore con PIN de seguridad y despacho de matching.
- **Ejecución:** `flutter test` arroja `17/17 pruebas aprobadas (100% éxito)`.
- **Cobertura LCOV:** Archivo generado en [coverage/lcov.info](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/coverage/lcov.info).

---

### 5.11 Integración y Pruebas de API (postman/)

Ubicadas en la carpeta [postman/](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/postman/):
- `DriveMe.postman_collection.json`: Colección con endpoints para Firebase Auth REST API y Cloud Firestore REST API:
  1. *Registro de Pasajero (Auth)*
  2. *Inicio de Sesión (Auth)*
  3. *Recuperar Contraseña (Auth)*
  4. *Crear Documento de Perfil en Firestore*
  5. *Crear Solicitud de Carrera (Firestore)*
  6. *Consultar Estado del Viaje (Firestore)*
  7. *Aceptar Carrera como Conductor (Firestore)*
  8. *Prueba Negativa: Acceso Denegado sin Token*
- `DriveMe.postman_environment.json`: Variables preconfiguradas para el proyecto `driveme-627a0`.
- `README.md`: Instrucciones para sustentación ejecutando Newman CLI o la interfaz de Postman.

---

### 5.12 Configuración de Plataforma Nativa Android

- **Configuración de Gradle:** [android/app/build.gradle](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/android/app/build.gradle) configurado con `compileSdk = 35`, `minSdkVersion = 23`, `targetSdkVersion = 35`.
- **Ofuscación y Reducción de Tamaño:** En la variante `release` están activos `minifyEnabled true` y `shrinkResources true`.
- **Reglas de ProGuard:** [android/app/proguard-rules.pro](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/android/app/proguard-rules.pro) contiene directivas para evitar que el compilador descarte clases serializables de Firebase, Google Maps y modelos del aplicativo.
- **Documento de Rendimiento:** [OPTIMIZACIONES.md](file:///c:/Users/Asus/Documents/driveMe/driveme_flutter_application-2/OPTIMIZACIONES.md) detalla las técnicas de profiláctico de memoria y optimización de compilación.

---

## 6. Flujos Operativos y Ciclos de Vida (Workflows)

```mermaid
stateDiagram-v2
    [*] --> SelectRole: Abre la App
    SelectRole --> Login: Iniciar Sesión
    SelectRole --> Register: Registrarse
    Login --> VerificarCorreo: ¿Email no verificado?
    Register --> VerificarCorreo: Envío automático de correo
    VerificarCorreo --> PasajeroHome: Verificado (Rol Pasajero)
    VerificarCorreo --> ConductorHome: Verificado (Rol Conductor)

    state PasajeroWorkflow {
        PasajeroHome --> SolicitarViaje: Elige destino en Ubaté
        SolicitarViaje --> BuscandoConductor: Crea viaje (Estado: requested)
        BuscandoConductor --> ViajeEnCurso: Conductor Acepta (Estado: accepted)
        ViajeEnCurso --> ResumenViaje: Finaliza viaje (Estado: completed)
        ResumenViaje --> CalificarViaje: Califación de 1 a 5 estrellas
        CalificarViaje --> PasajeroHome
    }

    state ConductorWorkflow {
        ConductorHome --> SolicitudEntrante: Recibe notificación en vivo
        SolicitudEntrante --> ViajeActivo: Presiona Aceptar
        ViajeActivo --> ValidarPIN: Presiona Pasajero a Bordo
        ValidarPIN --> ViajeActivo: PIN Correcto (Estado: in_progress)
        ViajeActivo --> ResumenGanancias: Presiona Finalizar Viaje (Estado: completed)
        ResumenGanancias --> ConductorHome
    }
```

### 6.1 Autenticación, Verificación y Control de Acceso
1. El usuario selecciona su rol en `SelectRoleView` (Pasajero o Conductor).
2. Se autentica con Correo/Contraseña o Google Sign-In.
3. El `GoRouter` inspecciona `isEmailVerified`. Si el correo no ha sido confirmado en el buzón, lo retiene en `VerificarCorreoView`.
4. Una vez confirmado, el router evalúa `usuario.role` y lo redirige automáticamente a su interfaz correspondiente.

### 6.2 Solicitud, Ruteo OSRM y Cálculo de Tarifas COP
1. En `SolicitarViajeView`, el pasajero establece origen (GPS automático) y destino (tocando el mapa o seleccionando un hito de Ubaté).
2. La app invoca el servicio de OSRM y dibuja la polilínea exacta por las vías de Ubaté.
3. Se calcula la distancia en kilómetros y el tiempo estimado en minutos.
4. `TarifaService` genera el costo en COP redondeado a la centena (ej: $6.000 COP).
5. Al pulsar "Solicitar Taxi", se genera un PIN numérico de 4 dígitos y se guarda el documento en la colección `rides` de Firestore.

### 6.3 Despacho y Asignación de Conductores (Matching)
1. `MatchingService` consulta en Firestore a los taxistas cuyo campo `isOnline == true`.
2. Filtra aquellos dentro del radio municipal de 10 km usando la fórmula de Haversine.
3. Ordena los candidatos por cercanía y asigna al más próximo mediante `currentNotifiedDriverId`.
4. El taxista recibe la alerta en tiempo real en `HomeConductorView` con un contador visual y datos del viaje.

### 6.4 Ciclo de Vida del Viaje y Código PIN de Seguridad
El viaje transita por los siguientes estados:
1. `requested`: Pasajero esperando taxi.
2. `accepted`: Conductor aceptó la solicitud y se despliega su información al pasajero.
3. `on_the_way`: Conductor en ruta hacia el punto de recogida.
4. `in_progress`: El pasajero aborda el vehículo. Para activar este estado, el conductor debe ingresar el **Código PIN de 4 dígitos** que el pasajero tiene visible en su pantalla.
5. `completed`: El taxista finaliza el viaje al llegar al destino. La pantalla del pasajero cambia automáticamente a `ResumenViajeView` y luego a `CalificarViajeView`.
6. `cancelled`: Cancelado por el usuario o por el taxista antes de iniciar la marcha.

### 6.5 Doble Modalidad de Pruebas: 1 Solo Dispositivo vs. 2 Dispositivos Físicos
Diseñado especialmente para la sustentación académica y pruebas de campo:
- **Modo 2 Dispositivos (Entorno Real):**
  - Dispositivo A (Pasajero) solicita la carrera.
  - Dispositivo B (Conductor) recibe la solicitud entrante en vivo vía Firestore, acepta, valida el PIN y completa la carrera.
- **Modo Piloto 1 Dispositivo (Demostración Autónoma):**
  - En `BuscandoConductorView`, el pasajero presiona el botón **"Simular Conductor Acepta (Piloto 1 Disp.)"**.
  - Firestore actualiza el documento asignando a Don Carlos Rodríguez (`conductor_demo_ubate`, Taxi `WDF-123`).
  - En `ViajeEnCursoView`, aparece una barra superior con botones interactivos que permiten transicionar el estado (`En Camino` -> `A Bordo` -> `Finalizar Carrera`) sin requerir un segundo celular.

### 6.6 Contactos de Confianza y Compartir Carrera
- El pasajero registra hasta varios contactos de confianza en `GestionContactosView` (guardados en subcolección privada en Firestore).
- Durante un viaje activo, el pasajero presiona **"Compartir Viaje"**. La app copia una ficha textual estructurada con los datos del conductor, placas, origen, destino y PIN de seguridad para ser pegada en WhatsApp o enviada por SMS.

### 6.7 Panel de Documentos Legales del Conductor
- En `GestionDocumentosView`, el jurado evaluador o el conductor pueden inspeccionar el estado de vigencia del SOAT, Revisión Tecnomecánica, Licencia C1 y Tarjeta de Operación del taxi, sustentando el apego al marco legal del transporte en Colombia.

---

## 7. Fórmulas y Lógica de Negocio Central

### Fórmula de Haversine (Distancia Geodésica):
Implementada en `LocationService.calculateDistanceKm`:
$$\Delta lat = (lat_2 - lat_1) \cdot \frac{\pi}{180}$$
$$\Delta lon = (lon_2 - lon_1) \cdot \frac{\pi}{180}$$
$$a = \sin^2\left(\frac{\Delta lat}{2}\right) + \cos(lat_1 \cdot \frac{\pi}{180}) \cdot \cos(lat_2 \cdot \frac{\pi}{180}) \cdot \sin^2\left(\frac{\Delta lon}{2}\right)$$
$$c = 2 \cdot \text{atan2}(\sqrt{a}, \sqrt{1 - a})$$
$$\text{Distancia (km)} = 6371.0 \cdot c$$

### Fórmula de Tarifación para Ubaté (COP):
Implementada en `TarifaService.calcularTarifa`:
$$\text{Estimado} = \left(\text{Tarifa Base} + (\text{Distancia en km} \cdot 1.200) + (\text{Duración en min} \cdot 200)\right) \cdot \text{Multiplicador}$$
$$\text{Precio Final} = \max\left(6.000, \text{round}\left(\frac{\text{Estimado}}{100}\right) \cdot 100\right)$$
- Donde:
  - $\text{Tarifa Base} = \$3.000\text{ COP}$
  - $\text{Costo por km} = \$1.200\text{ COP}$
  - $\text{Costo por minuto} = \$200\text{ COP}$
  - $\text{Carrera Mínima Urbana Ubaté} = \$6.000\text{ COP}$
  - Redondeo a la centena más cercana (ej: $\$6.340 \to \$6.300$, $\$6.360 \to \$6.400$).

---

## 8. Instrucciones de Mantenimiento y Comandos Útiles

### Análisis Estático de Código:
Para verificar que el código cumple con todas las reglas oficiales de Dart y Flutter:
```bash
flutter analyze
# Debe retornar: "No issues found!"
```

### Ejecución de Pruebas Unitarias:
```bash
flutter test
# Ejecuta las 17 pruebas unitarias con 100% de éxito
```

### Generación de Reporte de Cobertura de Código:
```bash
flutter test --coverage
# Genera el archivo coverage/lcov.info
```

### Compilación Release para Android:
```bash
flutter build apk --release
# Genera el APK optimizado y ofuscado mediante ProGuard en build/app/outputs/flutter-apk/app-release.apk
```

### Despliegue de Reglas e Índices de Firestore:
```bash
firebase deploy --only firestore:rules,firestore:indexes
```

---

> **Mensaje para IAs que continúen este desarrollo:**  
> Este repositorio sigue estrictamente los principios de código limpio, inmutabilidad funcional, inyección de dependencias con `GetIt` y tipado seguro con `Result<T>`. Cualquier nueva funcionalidad debe respetar la separación entre Dominio (entidades e interfaces), Datos (modelos y data sources) y Presentación (View y ViewModel). Bajo ninguna circunstancia deben utilizarse valores monetarios en dólares (USD) ni hardcodear llamadas directas a Firebase dentro de las vistas de Flutter.
