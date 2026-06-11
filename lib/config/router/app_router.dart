// app_router.dart — CONFIGURACIÓN DE NAVEGACIÓN CON GoRouter
// Define TODAS las rutas (pantallas) de la aplicación usando GoRouter.
// GoRouter es un router declarativo: declaras las rutas con sus paths y widgets,
// y él maneja la navegación (push, pop, reemplazar) automáticamente.
// Ventaja sobre Navigator.push(): soporta URLs, deep linking, botón atrás consistente.

// Importa NavigatorState de Flutter — necesario para la clave global del router
import 'package:flutter/material.dart';

// Importa Riverpod Provider para crear un provider que exponga el GoRouter
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Importa GoRouter — el paquete de navegación declarativa
import 'package:go_router/go_router.dart';

// Importa las 5 pantallas de la aplicación
import '../../features/weather/presentation/screens/splash_screen.dart';
import '../../features/weather/presentation/screens/home_screen.dart';
import '../../features/weather/presentation/screens/search_screen.dart';
import '../../features/weather/presentation/screens/detail_screen.dart';
import '../../features/weather/presentation/screens/settings_screen.dart';

// GlobalKey del NavigatorState raíz — una llave que identifica de forma única
// al Navigator que GoRouter crea internamente.
// Se usa para operaciones avanzadas (no es necesario para navegación básica).
// debugLabel es solo para depuración en Flutter DevTools
final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

// appRouterProvider — Provider de Riverpod que expone una instancia ÚNICA de GoRouter.
// Provider<T> es el provider más simple: crea un valor una vez y lo cachea para siempre.
// No necesita watch() porque GoRouter nunca cambia después de crearse.
// Provider<GoRouter> significa que este provider expone un objeto GoRouter
final appRouterProvider = Provider<GoRouter>((ref) {
  // GoRouter recibe la configuración de navegación completa
  return GoRouter(
    // Conecta el NavigatorState global al router
    navigatorKey: _rootNavigatorKey,

    // Ruta inicial cuando la app arranca: /splash
    // La SplashScreen se muestra por 2.8 segundos y luego redirige a /home
    initialLocation: '/splash',

    // Lista de rutas declarativas — cada GoRoute es una pantalla
    routes: [
      // Ruta /splash → SplashScreen (pantalla de bienvenida animada)
      // name: permite navegar con context.goNamed('splash') en vez de '/splash'
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Ruta /home → HomeScreen (pantalla principal con clima, pronóstico)
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),

      // Ruta /search → SearchScreen (buscador de ciudades con debounce)
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (context, state) => const SearchScreen(),
      ),

      // Ruta /detail → DetailScreen (detalle expandido del clima — PENDIENTE)
      GoRoute(
        path: '/detail',
        name: 'detail',
        builder: (context, state) => const DetailScreen(),
      ),

      // Ruta /settings → SettingsScreen (ajustes: tema oscuro, unidad temp)
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});
