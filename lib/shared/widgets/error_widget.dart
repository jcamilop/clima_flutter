// error_widget.dart — WIDGET DE ERROR REUTILIZABLE
// Muestra un mensaje de error con un icono y un botón opcional "Try Again".
// Se usa en HomeScreen cuando la API falla (sin internet, error del servidor, etc.).
// Es genérico: cualquier pantalla puede usarlo para mostrar errores de forma consistente.

import 'package:flutter/material.dart';

// AppErrorWidget — widget de error estándar para toda la app.
// StatelessWidget porque todo viene por parámetros
class AppErrorWidget extends StatelessWidget {
  // Mensaje de error a mostrar (ej: "No internet connection. Please check your network.")
  final String message;

  // Callback opcional para el botón "Try Again".
  // Si es null, el botón no se muestra.
  // En HomeScreen: onRetry = () => ref.invalidate(weatherProvider(city))
  final VoidCallback? onRetry;

  const AppErrorWidget({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ICONO DE ERROR — grande (64px) y con el color error del tema
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),

            const SizedBox(height: 16),

            // MENSAJE DE ERROR — bodyLarge centrado
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),

            // BOTÓN "TRY AGAIN" — solo si onRetry no es null.
            // FilledButton.tonalIcon: botón relleno con tono secundario y un icono.
            // El botón ejecuta onRetry cuando se presiona
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              FilledButton.tonalIcon(
                onPressed: onRetry,  // Callback que invalida el provider
                icon: const Icon(Icons.refresh),    // Icono de recargar
                label: const Text('Try Again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
