// splash_screen.dart — PANTALLA DE BIENVENIDA (SPLASH)
// Es la PRIMERA pantalla que ve el usuario al abrir la app.
// Muestra una animación atractiva (icono, título, subtítulo) durante 2.8 segundos
// y luego navega automáticamente a /home (pantalla principal).
// Usa flutter_animate para animaciones fluidas y Google Fonts (Poppins) para tipografía.

// Importa Material Design — Scaffold, Container, Center, Column, etc.
import 'package:flutter/material.dart';

// Importa GoRouter — para navegar a /home después del splash
import 'package:go_router/go_router.dart';

// Importa flutter_animate — paquete de animaciones declarativas.
// Permite encadenar efectos como .fadeIn().scaleXY().shimmer() en cualquier widget
import 'package:flutter_animate/flutter_animate.dart';

// Importa Google Fonts — fuente Poppins para tipografía moderna
import 'package:google_fonts/google_fonts.dart';

// SplashScreen es un StatefulWidget porque necesita ejecutar código en initState()
// (el temporizador de 2.8s para navegar a /home).
// No es ConsumerWidget porque NO necesita providers — es puramente visual
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// _SplashScreenState — Estado mutable del SplashScreen
class _SplashScreenState extends State<SplashScreen> {
  // initState() — se ejecuta UNA SOLA VEZ cuando el widget se inserta en el árbol.
  // Aquí NO se puede usar context para navegar DIRECTAMENTE (el widget no está
  // completamente montado). Por eso usamos Future.delayed que ejecuta el callback
  // DESPUÉS de que initState termina, cuando el widget ya está montado
  @override
  void initState() {
    super.initState();

    // Crea un temporizador de 2800ms (2.8 segundos).
    // Después de ese tiempo, ejecuta la navegación a /home
    Future.delayed(const Duration(milliseconds: 2800), () {
      // mounted: verifica que el widget SIGA existiendo en el árbol.
      // Si el usuario cerró la app antes de los 2.8s, mounted es false y
      // NO navegamos (evita errores de "cancelled operation")
      if (mounted) context.go('/home');  // Navega a la pantalla principal
    });
  }

  // build() — CONSTRUYE LA UI del splash
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Fondo con gradiente de 4 colores (azul oscuro → púrpura)
        // Material 3 no tiene gradientes nativos, así que usamos BoxDecoration
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,      // El gradiente empieza arriba a la izquierda
            end: Alignment.bottomRight,    // Termina abajo a la derecha
            colors: [
              Color(0xFF1A1A2E),  // Azul medianoche
              Color(0xFF16213E),  // Azul marino
              Color(0xFF0F3460),  // Azul medio oscuro
              Color(0xFF533483),  // Púrpura
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,  // Centrado vertical
            children: [
              _buildAnimatedIcon(),      // Icono de nube animado
              const SizedBox(height: 32), // Espacio vertical fijo
              _buildAnimatedTitle(),     // Título "Clima Pro" animado
              const SizedBox(height: 12),
              _buildAnimatedSubtitle(),  // Subtítulo animado
            ],
          ),
        ),
      ),
    );
  }

  // _buildAnimatedIcon() — CREA EL ICONO DE NUBE CON ANIMACIONES
  // Usa Container circular con borde semitransparente y un icono de nube dentro
  Widget _buildAnimatedIcon() {
    return Container(
      width: 120,            // Ancho fijo
      height: 120,           // Alto fijo
      decoration: BoxDecoration(
        shape: BoxShape.circle,                           // Forma circular
        color: Colors.white.withValues(alpha: 0.1),       // Fondo blanco 10% opaco
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),     // Borde blanco 20% opaco
          width: 2,
        ),
      ),
      // Icono de nube redondeado (cloud_rounded)
      child: const Icon(
        Icons.cloud_rounded,
        size: 64,
        color: Colors.white,
      ),
    ).animate()  // Inicia la cadena de animaciones
      // fadeIn: aparece gradualmente (0 → 100% opacidad) en 600ms
      .fadeIn(duration: 600.ms, curve: Curves.easeOut)
      // scaleXY: escala desde 50% hasta 100% con rebote elástico en 800ms
      .scaleXY(begin: 0.5, end: 1.0, duration: 800.ms, curve: Curves.elasticOut)
      // then: espera 400ms antes del siguiente efecto
      .then(delay: 400.ms)
      // shimmer: efecto de brillo que se desliza sobre el icono durante 1200ms
      .shimmer(
        duration: 1200.ms,
        color: Colors.white.withValues(alpha: 0.3),
      );
  }

  // _buildAnimatedTitle() — CREA EL TÍTULO "Clima Pro" CON ANIMACIÓN
  Widget _buildAnimatedTitle() {
    return Text(
      'Clima Pro',
      // Usa Google Fonts Poppins con headlineLarge (tamaño grande) y personalización
      style: GoogleFonts.poppinsTextTheme().headlineLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w200,  // Peso fino (light) — elegante
            letterSpacing: 4,              // Espaciado entre letras — más moderno
          ),
    ).animate()  // Inicia animación
      .fadeIn(
        duration: 800.ms,
        delay: 400.ms,         // Aparece 400ms después del icono
        curve: Curves.easeOut,
      )
      // slideY: desliza desde abajo (30% de su altura) hasta su posición final
      .slideY(begin: 0.3, end: 0, duration: 600.ms, curve: Curves.easeOutCubic);
  }

  // _buildAnimatedSubtitle() — CREA EL SUBTÍTULO "Weather at a glance"
  Widget _buildAnimatedSubtitle() {
    return Text(
      'Weather at a glance',
      style: GoogleFonts.poppinsTextTheme().bodyLarge?.copyWith(
            color: Colors.white.withValues(alpha: 0.6),  // 60% opaco — secundario
            letterSpacing: 2,
          ),
    ).animate().fadeIn(
          duration: 800.ms,
          delay: 800.ms,  // Aparece 800ms después del icono (ya con el título visible)
          curve: Curves.easeOut,
        );
  }
}
