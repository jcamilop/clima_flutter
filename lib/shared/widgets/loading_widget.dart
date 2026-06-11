// loading_widget.dart — WIDGET DE CARGA (SPINNER + MENSAJE OPCIONAL)
// Widget reutilizable que muestra un indicador de progreso circular (spinner)
// con un mensaje opcional debajo.
// Se usa en HomeScreen mientras se espera la respuesta de la API del clima.
// Es genérico: puede usarse en cualquier pantalla que necesite mostrar "cargando..."

import 'package:flutter/material.dart';

// LoadingWidget — spinner centrado con mensaje opcional.
// StatelessWidget: no tiene estado. Solo muestra UI basada en parámetros
class LoadingWidget extends StatelessWidget {
  // Mensaje opcional que aparece debajo del spinner (ej: "Fetching weather...")
  final String? message;

  const LoadingWidget({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // CircularProgressIndicator — spinner nativo de Material Design.
          // strokeWidth: grosor del arco del spinner (3px)
          const SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),

          // Mensaje opcional — solo se muestra si message no es null
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,  // "!" porque sabemos que no es null (if lo garantiza)
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}
