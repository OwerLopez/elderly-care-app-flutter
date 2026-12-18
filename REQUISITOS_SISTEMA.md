# 📋 Especificación Técnica de Requisitos del Sistema - Cuidado Mayor

Este documento establece los requisitos técnicos, de hardware y de software necesarios para el despliegue y funcionamiento óptimo de la aplicación **Cuidado Mayor**, fundamentados en las librerías y arquitectura utilizadas (Flutter/Firebase/LocalNotifications).

---

## 1. Requisitos de Hardware (Dispositivo del Usuario Final) 📱

La aplicación ha sido optimizada para funcionar en dispositivos de gama media-baja, pero requiere ciertos mínimos para garantizar la ejecución de servicios en segundo plano.

| Componente | Requisito Mínimo | Requisito Recomendado | Fundamentación Técnica |
| :--- | :--- | :--- | :--- |
| **Procesador (CPU)** | Quad-core 1.4 GHz (ARMv7) | Octa-core 2.0 GHz (ARM64) | Necesario para la renderización fluida de la UI de Flutter (Skia Engine) y el procesamiento de texto a voz (`flutter_tts`). |
| **Memoria RAM** | 2 GB | 4 GB o más | El motor de Flutter consume ~150MB base. Los servicios de Firebase y Google Maps requieren memoria adicional. Menos de 2GB puede causar cierres del sistema operativo por OOM (Out of Memory). |
| **Almacenamiento** | 200 MB libres | 500 MB libres | El APK pesa ~60MB. Se requiere espacio adicional para la base de datos local SQLite (`sqflite`), caché de mapas y audios del sistema. |
| **Pantalla** | HD (720 x 1280) | FHD (1080 x 1920) | La interfaz implementa diseño responsivo y escalado de fuentes para accesibilidad visual (Textos grandes). |
| **Sensores** | GPS | GPS, Acelerómetro | **GPS**: Requerido por el paquete `geolocator` y API del clima. <br>**Acelerómetro**: Necesario si se activan funciones de detección de caídas o podómetro. |

---

## 2. Requisitos de Software (Sistema Operativo) 🤖

La arquitectura de notificaciones "inmunes a Doze Mode" impone restricciones específicas de software.

### Nivel de API Android
*   **Mínimo**: Android 5.0 (Lollipop) - API Level 21.
    *   *Razón*: Las dependencias de Firebase y Flutter modernas ya no soportan versiones anteriores (KitKat o inferior).
*   **Objetivo (Target)**: Android 14 (Upside Down Cake) - API Level 34.
    *   *Razón*: Cumplimiento con las nuevas políticas de seguridad de Google Play y gestión de permisos de alarmas exactas.

### Permisos Críticos del Sistema
El usuario **DEBE** conceder los siguientes permisos especiales para que la funcionalidad "Core" (Alarmas) opere:

1.  **`SCHEDULE_EXACT_ALARM`**: Vital para que los recordatorios suenen a la hora exacta y no en ventanas de mantenimiento del sistema.
2.  **`USE_FULL_SCREEN_INTENT`**: Permite que la alarma se muestre sobre la pantalla de bloqueo (estilo llamada entrante).
3.  **`FOREGROUND_SERVICE`**: Permite mantener el proceso auditivo activo mientras la app está minimizada.
4.  **`IGNORE_BATTERY_OPTIMIZATIONS`**:
    *   **Crítico en**: Xiaomi (MIUI), Oppo (ColorOS), Huawei (EMUI).
    *   **Acción**: El usuario debe configurar manualmente la app en "Inicio Automático" para evitar que el fabricante "mate" el proceso de la alarma.

---

## 3. Requisitos de Desarrollo (Entorno de Compilación) 🛠️

Para compilar, mantener o extender el proyecto, se requiere la siguiente configuración de entorno.

### Stack Tecnológico
*   **Framework**: Flutter SDK **3.38.3** (Channel Stable).
*   **Lenguaje**: Dart SDK **3.10.1**.
*   **Base de Datos Local**: SQLite (vía `sqflite` 2.3.0+).
*   **Backend as a Service (BaaS)**: Firebase (Auth, Firestore).

### Configuración del IDE
*   **Sistema Operativo**: Windows 10/11 (64-bit), macOS 13+, o Linux.
*   **IDE**: VS Code (con extensiones Dart/Flutter) o Android Studio Flamingo+.
*   **Java JDK**: Versión **17** (Obligatorio para compatibilidad con Gradle 8.0).

### Claves y Servicios Externos (API Keys)
Para una compilación exitosa, se necesitan los siguientes archivios de configuración (no incluidos en el repositorio público por seguridad):
1.  **`android/app/google-services.json`**: Vincula la app con el proyecto de Firebase.
2.  **OpenWeatherMap API Key**: Para el servicio de clima en `WeatherService`.

---

## 4. Fundamentación de la Arquitectura Híbrida 🏗️

El sistema utiliza una arquitectura **Offline-First** fundamentada en la fiabilidad:

1.  **Persistencia Local (`sqflite`):**
    *   **Por qué**: Un adulto mayor puede no tener conexión a internet permanente. Las alarmas **DEBEN** sonar independientemente de la red móvil.
    *   **Funcionamiento**: Los recordatorios se leen desde la base de datos interna del teléfono.

2.  **Sincronización en Nube (`cloud_firestore`):**
    *   **Por qué**: Respaldo de seguridad y monitoreo remoto por parte de cuidadores.
    *   **Funcionamiento**: Cuando se detecta conexión, los datos locales se replican en Firebase.

3.  **Sistema de Notificaciones (`flutter_local_notifications` + `timezone`):**
    *   **Por qué**: El sistema nativo de Alarmas de Android es restrictivo.
    *   **Solución**: Se utiliza `tz.local` (Timezone) para garantizar que la hora 15:00 sea las 15:00 de Perú (GMT-5), corrigiendo desfases UTC comunes en servidores.
