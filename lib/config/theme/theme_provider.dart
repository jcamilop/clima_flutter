// theme_provider.dart — PROVIDER DEL TEMA (CLARO/OSCURO)
// Este provider gestiona el modo de tema (light/dark) usando Riverpod + SharedPreferences.
// Cuando el usuario cambia el tema, se guarda en almacenamiento local para que persista
// entre sesiones. Al reiniciar la app, el tema recordado se carga automáticamente.

// Importa ThemeMode de Flutter — enum con valores: light, dark, system
import 'package:flutter/material.dart';

// Importa los providers de Riverpod para crear StateNotifierProvider
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Importa SharedPreferences para guardar/leer el tema de forma persistente
import 'package:shared_preferences/shared_preferences.dart';

// Importa nuestras constantes (storageKeyThemeMode)
import '../constants/app_constants.dart';

// ThemeModeNotifier es un StateNotifier — una clase de Riverpod que maneja
// estado MUTABLE. StateNotifier<ThemeMode> significa que el estado es un ThemeMode.
// El estado inicial es ThemeMode.light (constructor llama a super con light).
// La ventaja sobre setState(): cualquier widget puede escuchar cambios desde cualquier parte
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  // Constructor: inicializa el estado como ThemeMode.light
  // super(ThemeMode.light) le dice a StateNotifier que el valor inicial es light
  ThemeModeNotifier() : super(ThemeMode.light);

  // toggleTheme() — CAMBIA entre claro y oscuro y guarda la preferencia.
  // Es un Future<void> porque usa SharedPreferences (operación asíncrona)
  Future<void> toggleTheme() async {
    // Calcula el nuevo modo: si era light → dark, si era dark → light
    final newMode =
        state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;

    // Actualiza el estado — Riverpod NOTIFICA automáticamente a todos los
    // widgets que están haciendo ref.watch(themeModeProvider).
    // La UI se reconstruye al instante SIN llamar a setState()
    state = newMode;

    // Obtiene la instancia singleton de SharedPreferences (conexión al almacén local)
    final prefs = await SharedPreferences.getInstance();

    // Guarda el nombre del modo ("light" o "dark") como string en el almacén local.
    // setString() escribe en el archivo de preferencias del dispositivo.
    // La clave es AppConstants.storageKeyThemeMode = 'theme_mode'
    await prefs.setString(AppConstants.storageKeyThemeMode, newMode.name);
  }

  // setThemeMode() — ESTABLECE un modo específico (útil para restaurar al iniciar).
  // Es idéntico a toggleTheme pero recibe el modo como parámetro en vez de calcularlo
  Future<void> setThemeMode(ThemeMode mode) async {
    // Actualiza el estado con el modo recibido
    state = mode;

    // Persiste el cambio en SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.storageKeyThemeMode, mode.name);
  }
}

// themeModeProvider — EXPONE ThemeModeNotifier al árbol de Riverpod.
// StateNotifierProvider<ThemeModeNotifier, ThemeMode> significa:
// - Primer tipo: la clase del notifier (ThemeModeNotifier)
// - Segundo tipo: el tipo del estado (ThemeMode)
// Cualquier widget puede:
//   ref.watch(themeModeProvider) → obtiene el ThemeMode actual (se suscribe a cambios)
//   ref.read(themeModeProvider.notifier).toggleTheme() → llama métodos sin suscribirse
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  // Crea una nueva instancia del notifier — Riverpod la mantiene viva mientras
  // haya algún widget escuchando, y la destruye cuando todos dejan de escuchar
  // (auto-dispose, aunque aquí no usamos .autoDispose explícitamente)
  return ThemeModeNotifier();
});
