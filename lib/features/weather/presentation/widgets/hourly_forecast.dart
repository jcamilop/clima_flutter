// hourly_forecast.dart — PRONÓSTICO POR HORA (LISTA HORIZONTAL)
// Muestra el pronóstico del clima para las próximas horas en una lista
// desplazable horizontalmente. Cada ítem muestra:
//   - Hora (o "Now" para la primera)
//   - Icono del clima
//   - Temperatura
// Envuelto en GlassCard para el efecto glassmorphism

import 'package:flutter/material.dart';

// Extensiones de contexto (textTheme, colors) y datetime (hour12)
import 'package:clima_flutter/shared/extensions/context_extensions.dart';
import 'package:clima_flutter/shared/extensions/datetime_extensions.dart';

// Entidad de dominio HourlyForecast (lista de pronósticos por hora)
import 'package:clima_flutter/features/weather/domain/entities/hourly_forecast.dart';

// GlassCard para el efecto de vidrio
import 'glass_card.dart';

// HourlyForecastWidget — lista horizontal de pronósticos hora por hora.
// StatelessWidget porque no tiene estado propio
class HourlyForecastWidget extends StatelessWidget {
  final List<HourlyForecast> forecasts;  // Lista de pronósticos a mostrar

  const HourlyForecastWidget({super.key, required this.forecasts});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,  // Alineación izquierda
        children: [
          // ENCABEZADO: icono de reloj + título "Hourly Forecast"
          Row(
            children: [
              Icon(Icons.schedule, size: 18, color: context.colors.primary),
              const SizedBox(width: 8),
              Text(
                'Hourly Forecast',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // LISTA HORIZONTAL DE PRONÓSTICOS
          // SizedBox con altura fija de 110px para el contenido
          SizedBox(
            height: 110,
            child: ListView.separated(
              // scrollDirection: Axis.horizontal — desplazamiento lateral
              scrollDirection: Axis.horizontal,
              itemCount: forecasts.length,  // Número de horas a mostrar (~168)
              separatorBuilder: (_, _) =>
                  const SizedBox(width: 16),  // Separación entre ítems
              itemBuilder: (context, index) {
                final forecast = forecasts[index];  // Pronóstico de esta hora
                final isNow = index == 0;             // La primera hora es "Now"
                final hour = forecast.time.hour12;    // "2 PM" o "2 AM" (extensión)

                // Cada ítem tiene 64px de ancho fijo
                return SizedBox(
                  width: 64,
                  child: Column(
                    children: [
                      // HORA: "Now" para la primera, "2 PM" para las demás
                      // Si es "Now", se resalta con el color primario
                      Text(
                        isNow ? 'Now' : hour,
                        style: context.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isNow ? context.colors.primary : null,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // ICONO DEL CLIMA — imagen de 32x32 desde la API
                      // errorBuilder: muestra un icono por defecto si falla la carga
                      Image.network(
                        forecast.iconUrl,
                        width: 32,
                        height: 32,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.cloud, size: 24),
                      ),

                      const SizedBox(height: 8),

                      // TEMPERATURA — "27°" sin decimales
                      Text(
                        '${forecast.temperature.round()}°',
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
