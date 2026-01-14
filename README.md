# Cuidado Mayor - Elderly Care App 🏥👴👵

Una solución integral desarrollada en **Flutter** diseñada para mejorar la calidad de vida y la autonomía de los adultos mayores, así como brindar tranquilidad a sus cuidadores.

## 📋 Informe Técnico y Documentación Completa

### 1. Introducción Teórica
El envejecimiento poblacional plantea retos significativos en la gestión de la salud y el bienestar. **Cuidado Mayor** aborda estos retos mediante una interfaz simplificada (UX para adultos mayores) y sistemas de alerta robustos. La aplicación combina la inmediatez de la tecnología móvil con procesos de automatización de recordatorios de medicación y monitoreo de signos vitales.

### 2. Arquitectura del Sistema
La aplicación utiliza un patrón arquitectónico **MVVM (Model-View-ViewModel)**:
- **Modelos**: Estructuras de datos claras para Recordatorios, Contactos y Signos Vitales.
- **Vistas**: Diseñadas con principios de accesibilidad (alto contraste, tipografía escalable).
- **ViewModels (Provider)**: Maneja la lógica de negocio, el estado de la aplicación y la comunicación con los servicios.

### 3. Stack Tecnológico
- **Frontend**: Flutter / Dart.
- **Gestión de Estado**: Provider.
- **Base de Datos Local**: SQLite (sqflite) para funcionamiento offline.
- **Persistencia en la Nube**: Firebase (Authentication & Cloud Firestore).
- **Notificaciones**: `flutter_local_notifications` + `timezone`.
- **Servicios de Voz**: Text-to-Speech (TTS) para retroalimentación auditiva.

### 4. Innovación Tecnológica: Sistema de Alarmas "Resistente"
Uno de los mayores retos técnicos fue superar las restricciones de ahorro de energía de fabricantes como **Oppo, Xiaomi y Huawei**. 

**Solución Implementada:**
- **Canales Inmutables**: Creación de canales de notificación con IDs fijos para evitar bloqueos del sistema.
- **Detección Automática de Oppo/Xiaomi**: La app detecta el primer inicio y redirige al usuario para activar el "Inicio Automático" (Auto-start), permiso crucial para que las alarmas suenen con la app cerrada.
- **Configuración Híbrida**: Notificaciones de alta importancia con vibración persistente y botones de acción rápida directos en la barra de notificaciones.
- **Sincronización Crítica**: Manejo de zonas horarias locales (Perú) asegurando que el `DateTime` para la alarma coincida exactamente con la intención del usuario.

### 5. Funcionalidades Clave
- **Recordatorios de Medicación**: Gestión de dosis y stock.
- **Agenda de Citas**: Calendario interactivo de salud.
- **Botón de Emergencia**: Acceso rápido a contactos de confianza.
- **Signos Vitales**: Registro y visualización gráfica (Gráficos estadísticos).
- **Ejercicios Cognitivos**: Juegos integrados como Sopa de Letras.
- **Asistente de Voz**: Lee los recordatorios para evitar confusiones.

### 6. Configuración de Firebase y Nube
La aplicación está vinculada a una instancia de Firebase que sincroniza:
- Perfil del usuario.
- Lista de recordatorios (se actualiza automáticamente al agregar o confirmar tomas).
- Historial de actividad.
- Ajustes de accesibilidad.

---

## 🛠️ Guía de Instalación y Desarrollo

### Requisitos
- Flutter SDK (Última versión estable).
- Android SDK / Java JDK.

### Instrucciones
1. Clonar el repositorio:
   ```bash
   git clone https://github.com/oFrank777/elderly-care-app-flutter.git
   ```
2. Instalar dependencias:
   ```bash
   flutter pub get
   ```
3. Ejecutar en dispositivo/emulador:
   ```bash
   flutter run
   ```

---

## 👨‍💻 Detalles de Programación de Alarma (Fix Oppo/Android 14)
El servicio `NotificationService` fue reconstruido para manejar:
- `Importance.high` para evitar bloqueos de sistema.
- `Priority.high` para aparecer sobre otras apps.
- `VibrationPattern` extendido para despertar al usuario.
- Sincronización automática con Firebase cada vez que se marca una dosis como tomada.

---

**Desarrollado para:** Mejora del Cuidado de la Salud en Adultos Mayores.
**Estado del Proyecto:** Funcional con optimización para dispositivos restringidos.
