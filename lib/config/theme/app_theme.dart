// app_theme.dart — CONFIGURACIÓN DEL TEMA VISUAL (CLARO Y OSCURO)
// Define los colores, tipografía, formas y estilos que se aplican en TODA la app.
// Usa Material 3 (Material You) que genera una paleta coherente a partir de un color semilla.
// También integra Google Fonts (Poppins) para tipografía moderna.

// Importa el paquete central de Flutter para widgets Material y temas
import 'package:flutter/material.dart';

// Importa Google Fonts: permite usar fuentes de Google sin descargar archivos.
// En pubspec.yaml declaramos google_fonts y Flutter las descarga la primera vez
import 'package:google_fonts/google_fonts.dart';

// Clase con constructor privado — solo expone propiedades static.
// Agrupa los temas (lightTheme, darkTheme) en un solo lugar
class AppTheme {
  // Constructor privado — evita instanciación
  AppTheme._();

  // TEMA CLARO — se aplica cuando themeMode es ThemeMode.light
  // ThemeData es el objeto que MaterialApp.router lee para estilizar toda la UI
  static ThemeData lightTheme = ThemeData(
    // Habilita Material 3 (Material You): esquinas más redondeadas, colores dinámicos,
    // elevaciones sutiles. Si es false, usa Material 2 (más plano y cuadrado)
    useMaterial3: true,

    // Define si es tema claro u oscuro — afecta fondos, sombras, contraste
    brightness: Brightness.light,

    // ColorScheme.fromSeed() GENERA una paleta completa de ~20 colores a partir
    // de UN SOLO color semilla (#4A90D9 = azul medio).
    // Incluye: primary, secondary, tertiary, error, surface, onPrimary, etc.
    // Todos armonizan automáticamente. Ventaja: no hay que elegir 20 colores manualmente
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4A90D9),  // Azul semilla — de aquí nacen todos los colores
      brightness: Brightness.light,         // Genera variantes claras
    ),

    // Configura la tipografía global usando Google Fonts "Poppins".
    // GoogleFonts.poppinsTextTheme() devuelve un TextTheme con todos los estilos
    // (headlineLarge, bodyMedium, labelSmall, etc.) en fuente Poppins
    textTheme: GoogleFonts.poppinsTextTheme(),

    // Tema de la AppBar (barra superior) — se aplica a todas las AppBars sin configurar
    appBarTheme: const AppBarTheme(
      centerTitle: true,    // El título aparece centrado, no alineado a la izquierda
      elevation: 0,         // Sin sombra — se ve más plano y moderno
    ),

    // Tema de las tarjetas (Card widget) — estilo por defecto
    cardTheme: CardThemeData(
      elevation: 0,   // Sin sombra — usamos nuestro propio GlassCard con sombra personalizada
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),  // Esquinas redondeadas en todas las cards
      ),
    ),

    // Tema de los campos de texto (TextField) — estilo global
    inputDecorationTheme: InputDecorationTheme(
      filled: true,   // Fondo relleno (no transparente) — se ve mejor con glassmorphism
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),   // Esquinas redondeadas
        borderSide: BorderSide.none,               // Sin borde visible — solo fondo
      ),
    ),
  );

  // TEMA OSCURO — misma estructura que lightTheme pero con brightness: dark
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4A90D9),  // MISMO color semilla — genera variantes oscuras
      brightness: Brightness.dark,          // Ahora produce colores sobre fondo oscuro
    ),

    // Para el tema oscuro, pasamos el textTheme de ThemeData.dark() como base.
    // Esto asegura que los textos tengan colores adecuados sobre fondo oscuro.
    // GoogleFonts.poppinsTextTheme() aplica Poppins sobre la configuración base
    textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),

    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
