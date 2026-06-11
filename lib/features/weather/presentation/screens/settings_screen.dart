// settings_screen.dart — PANTALLA DE AJUSTES
// Permite al usuario configurar preferencias de la app.
// Actualmente solo tiene: Dark Mode (tema oscuro).
// Es un ConsumerWidget porque necesita escuchar y modificar el themeModeProvider.

import 'package:flutter/material.dart';

// Riverpod ConsumerWidget — permite ref.watch() y ref.read() para providers
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider del tema (claro/oscuro con persistencia en SharedPreferences)
import 'package:clima_flutter/config/theme/theme_provider.dart';

// SettingsScreen — PANTALLA DE AJUSTES.
// ConsumerWidget: escucha el tema actual para mostrar el switch en el estado correcto.
// No necesita ConsumerStatefulWidget porque el único estado (themeMode) viene de un provider
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch(themeModeProvider) — se SUSCRIBE al modo de tema actual.
    // Cuando el usuario cambia el tema, este widget se RECONSTRUYE automáticamente
    final themeMode = ref.watch(themeModeProvider);

    // Determina si el tema actual es oscuro (para el valor del switch)
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      // AppBar con título "Settings"
      appBar: AppBar(title: const Text('Settings')),

      // ListView: lista vertical desplazable de opciones de configuración
      body: ListView(
        children: [
          // SwitchListTile — una fila con título, subtítulo y switch (on/off).
          // Es la combinación de ListTile + Switch en un solo widget
          SwitchListTile(
            title: const Text('Dark Mode'),        // Texto principal
            subtitle: const Text('Toggle dark theme'),  // Texto secundario
            value: isDark,                          // Estado actual del switch
            onChanged: (_) {
              // ref.read().toggleTheme() — llama al método del notifier para
              // CAMBIAR entre light/dark. Usamos read() en vez de watch() porque
              // SOLO necesitamos ejecutar la acción, no escuchar cambios aquí
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
        ],
      ),
    );
  }
}
