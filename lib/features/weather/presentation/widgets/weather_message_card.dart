// weather_message_card.dart — TARJETA DE TEMPERATURA EN FAHRENHEIT + MENSAJE DEL CLIMA
// Esta tarjeta se muestra debajo de WeatherCard (tarjeta principal) y contiene:
//   1. Temperatura actual convertida a grados Fahrenheit (calculada desde °C)
//   2. Mensaje textual sobre el clima, obtenido de una API externa
//      - Si message.show es true: muestra message.value
//      - Si message.show es false: muestra "No disponible"
// La temperatura en Fahrenheit se calcula con un getter de la entidad Weather:
//   weather.temperatureFahrenheit = (temperature * 9/5) + 32

import 'package:flutter/material.dart';
import 'package:clima_flutter/shared/extensions/context_extensions.dart';
import 'package:clima_flutter/features/weather/domain/entities/weather_message.dart';
import 'glass_card.dart';

// WeatherMessageCard — tarjeta con °F y mensaje opcional del clima.
// Recibe:
//   - temperatureCelsius: para calcular y mostrar °F
//   - message: el mensaje de la API (si es null o show=false, muestra "No disponible")
class WeatherMessageCard extends StatelessWidget {
  final double temperatureCelsius;    // Temperatura en °C (para calcular °F)
  final WeatherMessage? message;       // Mensaje de la API (puede ser null si falló la carga)

  const WeatherMessageCard({
    super.key,
    required this.temperatureCelsius,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    // Calcula Fahrenheit usando la misma fórmula: (°C × 9/5) + 32
    final fahrenheit = (temperatureCelsius * 9 / 5) + 32;

    // Determina qué texto mostrar:
    // - Si message no es null y message.show es true → muestra message.value
    // - Si message es null o message.show es false → muestra "No disponible"
    final displayMessage = (message != null && message!.show)
        ? message!.value
        : 'No disponible';

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // FILA 1: Temperatura en Fahrenheit
          Row(
            children: [
              Icon(Icons.thermostat, size: 18, color: context.colors.primary),
              const SizedBox(width: 8),
              Text(
                '${fahrenheit.toStringAsFixed(1)}°F',
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // FILA 2: Mensaje del clima (o "No disponible")
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 18, color: context.colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  displayMessage,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: (message != null && message!.show)
                        ? null
                        : context.colors.onSurface.withValues(alpha: 0.5),
                    fontStyle: (message != null && message!.show)
                        ? FontStyle.normal
                        : FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
