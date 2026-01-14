import 'package:flutter/material.dart';

class AppTheme {
  static const Color azulPrimario = Color(0xFF2196F3);
  static const Color azulFuerte = Color(0xFF0D47A1); // Para alto contraste
  static const Color azulAcento = Color(0xFFE3F2FD);
  static const Color verdeExito = Color(0xFF4CAF50);
  static const Color rojoError = Color(0xFFF44336);
  static const Color fondoClaro = Color(0xFFF8F9FA);
  static const Color textoOscuro = Color(0xFF212121);
  static const Color textoNegroPuro = Color(0xFF000000); // Para alto contraste
  static const Color textoGris = Color(0xFF757575);

  static ThemeData getTheme(bool altoContraste) {
    // Definir colores base según modo
    final primary = altoContraste ? const Color(0xFF00BFFF) : azulPrimario; // Cyan en modo oscuro para contraste
    final background = altoContraste ? Colors.black : fondoClaro;
    final surface = altoContraste ? const Color(0xFF121212) : Colors.white;
    final text = altoContraste ? Colors.white : textoOscuro;
    final border = altoContraste ? Colors.white : Colors.transparent;

    return ThemeData(
      primaryColor: primary,
      scaffoldBackgroundColor: background,
      useMaterial3: true,
      
      // Esquema de colores completo
      colorScheme: ColorScheme(
        brightness: altoContraste ? Brightness.dark : Brightness.light,
        primary: primary,
        onPrimary: altoContraste ? Colors.black : Colors.white,
        secondary: altoContraste ? Colors.yellowAccent : azulAcento,
        onSecondary: Colors.black,
        error: rojoError,
        onError: Colors.white,
        surface: surface,
        onSurface: text,
      ),

      textTheme: TextTheme(
        headlineLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: text),
        headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: text),
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: text),
        bodyLarge: TextStyle(fontSize: 20, color: text),
        bodyMedium: TextStyle(fontSize: 18, color: text),
      ),
      
      // Botones Elevados
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: altoContraste ? Colors.black : Colors.white,
          minimumSize: const Size(double.infinity, 56), 
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          side: altoContraste ? const BorderSide(color: Colors.white, width: 2) : BorderSide.none,
        ),
      ),
      
      // Botones Outlined
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary, width: altoContraste ? 3 : 2),
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
      ),
      
      // Tarjetas (Cards)
      cardTheme: CardThemeData(
        elevation: altoContraste ? 0 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          side: altoContraste ? const BorderSide(color: Colors.white, width: 1) : BorderSide.none,
        ),
        color: surface,
      ),
      
      // Diálogos

      
      // AppBars
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        iconTheme: IconThemeData(color: text),
      ),
      
      // Iconos
      iconTheme: IconThemeData(color: altoContraste ? primary : azulPrimario),
    );
  }

  // Mantener por compatibilidad si es necesario
  static ThemeData get lightTheme => getTheme(false);
}
