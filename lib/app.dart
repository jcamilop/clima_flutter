// app.dart — WIDGET RAÍZ DE LA APLICACIÓN
// Este archivo define el widget principal ClimaApp que se renderiza en toda la app.
// Es responsable de configurar el tema (claro/oscuro) y el router (navegación).
// Es llamado desde main.dart dentro del ProviderScope de Riverpod.

// Importa Material Design: nos da acceso a MaterialApp, ThemeData, colores, etc.
import 'package:flutter/material.dart';

// Importa Riverpod ConsumerWidget: necesitamos escuchar providers (tema, router)
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Importa nuestros temas personalizados (colores, tipografía Poppins)
import 'config/theme/app_theme.dart';

// Importa el provider del modo de tema (light/dark con persistencia)
import 'config/theme/theme_provider.dart';

// Importa el provider del router (GoRouter con todas las rutas)
import 'config/router/app_router.dart';

// ClimaApp es el widget raíz — un ConsumerWidget de Riverpod.
// ConsumerWidget es como StatelessWidget pero con acceso a ref para leer providers.
// No tiene estado mutable: todo lo que necesita viene de providers externos
class ClimaApp extends ConsumerWidget {
  // Constructor constante con super.key opcional.
  // key se usa para identificar widgets en el árbol (útil para tests y animaciones)
  const ClimaApp({super.key});

  // Método build() — todo widget en Flutter debe implementarlo.
  // Flutter llama a build() para renderizar el widget en pantalla.
  // En ConsumerWidget, build() recibe un parámetro adicional: WidgetRef ref
  // ref es la "llave" para leer providers de Riverpod
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch() se SUSCRIBE al provider themeModeProvider.
    // Cuando el usuario cambie el tema, watch() detecta el cambio y RECONSTRUYE
    // este widget automáticamente. Sin setState(), sin listener manual
    final themeMode = ref.watch(themeModeProvider);

    // ref.watch() del provider que contiene la configuración del GoRouter.
    // Necesita watch() y no read() porque queremos que se reconstruya si
    // el router cambia (aunque en esta app no cambia, es buena práctica)
    final router = ref.watch(appRouterProvider);

    // MaterialApp.router es la versión de MaterialApp que usa GoRouter
    // en vez del Navigator.push/pop tradicional.
    // routerConfig reemplaza a routes: /home y Navigator.push()
    return MaterialApp.router(
      // Título que aparece en la ventana (Android task switcher, Windows title bar)
      title: 'Clima Pro',

      // Oculta el banner rojo "Debug" en la esquina superior derecha
      debugShowCheckedModeBanner: false,

      // Tema para modo claro — define colores, tipografía, formas de toda la app
      theme: AppTheme.lightTheme,

      // Tema para modo oscuro — se activa cuando themeMode == ThemeMode.dark
      darkTheme: AppTheme.darkTheme,

      // themeMode controla qué tema se aplica:
      // ThemeMode.light  → usa theme (claro)
      // ThemeMode.dark   → usa darkTheme (oscuro)
      // ThemeMode.system → sigue la configuración del dispositivo
      themeMode: themeMode,

      // routerConfig recibe el GoRouter que define TODAS las rutas de la app.
      // GoRouter maneja la navegación con URLs como '/home', '/search', etc.
      routerConfig: router,
    );
  }
}
