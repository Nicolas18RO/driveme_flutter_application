# Guía de Ejecución de Pruebas Postman — DriveMe (PGC 8)

Este directorio contiene la suite de pruebas REST automatizadas para demostrar la conexión real entre la aplicación **DriveMe** y los servicios de **Google Firebase** (Authentication, Cloud Firestore y Realtime Database), así como la validación de reglas de seguridad (`Security Rules`).

---

## 📁 Archivos Incluidos

1. **`DriveMe.postman_collection.json`**:
   - Contiene 8 endpoints organizados en 4 carpetas:
     - `1. Firebase Auth REST`: Registro, Login y verificación de correo.
     - `2. Cloud Firestore REST`: Lectura de perfil de usuario y creación de viaje con datos de Ubaté (tarifas en COP).
     - `3. Realtime Database REST`: Actualización y lectura de geolocalización GPS en tiempo real.
     - `4. Pruebas Negativas de Seguridad`: Verificación de rechazo (HTTP 401/403) ante accesos no autorizados.
2. **`DriveMe.postman_environment.json`**:
   - Variables de entorno preconfiguradas para el proyecto Firebase `driveme-627a0`.
   - Variables dinámicas (`id_token`, `local_id`, `refresh_token`) extraídas automáticamente al iniciar sesión.

---

## 🚀 Pasos para Importar y Ejecutar en Postman

### 1. Importar a Postman
1. Abre Postman Desktop o Web.
2. Haz clic en el botón **Import** (esquina superior izquierda).
3. Selecciona los dos archivos JSON:
   - `postman/DriveMe.postman_collection.json`
   - `postman/DriveMe.postman_environment.json`
4. En la esquina superior derecha de Postman, selecciona el entorno activo: **"DriveMe - Production (driveme-627a0)"**.

### 2. Ejecutar la Colección Completa (Runner)
1. Haz clic secundario sobre la colección **DriveMe API - Pruebas de Integración y Seguridad (Ubaté)**.
2. Selecciona **Run Collection**.
3. Asegúrate de que el orden de ejecución comience por `1.1 Iniciar Sesión`, ya que esta petición obtiene el `idToken` que autoriza a las demás.
4. Presiona **Run DriveMe API...**.
5. Verás el reporte con todas las aserciones de prueba en verde (`200 OK`, `Token recibido`, `401 Unauthorized en pruebas negativas`).

---

## 💻 Ejecución por Consola con Newman (Para Sustentación)

Si deseas generar un reporte en PDF o HTML directamente desde la terminal durante la sustentación:

```bash
# Instalar newman si no está disponible
npm install -g newman newman-reporter-htmlextra

# Ejecutar la colección contra el entorno
newman run postman/DriveMe.postman_collection.json -e postman/DriveMe.postman_environment.json -r cli,htmlextra --reporter-htmlextra-export reporte_pruebas_driveme.html
```

---

## 🔒 Evidencia Académica de Seguridad

- **Prueba 4.1 y 4.2**: Demuestran formalmente ante el jurado calificador que nadie puede leer o alterar datos de pasajeros o conductores sin un token JWT emitido y validado por Firebase Authentication.
- **Tarifas y Coordenadas Reales**: Las solicitudes utilizan coordenadas GPS del Parque Principal de Ubaté (`5.3082, -73.8169`) y el Hospital El Salvador (`5.3125, -73.8198`) con tarifas calculadas en Pesos Colombianos (COP).
