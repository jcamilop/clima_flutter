// weather_card.dart — TARJETA PRINCIPAL DEL CLIMA
// Muestra la información MÁS IMPORTANTE del clima actual:
//   - Ciudad y país
//   - Icono del clima (imagen desde la API)
//   - Temperatura grande
//   - Condición textual
//   - Humedad y velocidad del viento
//   - Última actualización
// Es la tarjeta principal que aparece en HomeScreen, arriba del todo

import 'package:flutter/material.dart';

// Extensiones de contexto para acceder a textTheme, colors, etc.
import 'package:clima_flutter/shared/extensions/context_extensions.dart';

// Importa GlassCard para el efecto glassmorphism de fondo
import 'glass_card.dart';

// WeatherCard — widget que muestra el resumen del clima actual.
// StatelessWidget: todo lo que necesita viene por parámetros (no tiene estado propio)
class WeatherCard extends StatelessWidget {
  final String cityName;       // Nombre de la ciudad
  final String country;        // País
  final double temperature;    // Temperatura actual
  final String condition;      // Condición (Sunny, Cloudy, etc.)
  final String iconUrl;        // URL del icono del clima
  final int humidity;          // Humedad (0-100%)
  final double windSpeed;      // Viento en km/h
  final String lastUpdated;    // String de la última actualización

  const WeatherCard({
    super.key,
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.condition,
    required this.iconUrl,
    required this.humidity,
    required this.windSpeed,
    required this.lastUpdated,
  });

  @override
  Widget build(BuildContext context) {
    // Envuelve todo en GlassCard para el efecto de vidrio esmerilado
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
      child: Column(
        children: [
          // NOMBRE DE LA CIUDAD — headlineSmall con peso semibold
          Text(
            cityName,
            style: context.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          // PAÍS — solo si no está vacío (bodySmall, 60% opaco)
          if (country.isNotEmpty)
            Text(
              country,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.onSurface.withValues(alpha: 0.6),
              ),
            ),

          const SizedBox(height: 12),

          // ICONO DEL CLIMA — imagen desde la API de WeatherAPI.
          // errorBuilder: si la URL falla o no hay internet, muestra un icono
          // de nube como fallback visual en vez de un broken image
          Image.network(
            iconUrl,
            width: 80,
            height: 80,
            errorBuilder: (_, _, _) =>
                const Icon(Icons.cloud, size: 80),
          ),

          const SizedBox(height: 4),

          // TEMPERATURA — displayLarge (muy grande) con peso fino (light).
          // .round() redondea al entero más cercano.
          // Se muestra como "25°" (sin decimales para estilo más limpio)
          Text(
            '${temperature.round()}°',
            style: context.textTheme.displayLarge?.copyWith(
              fontWeight: FontWeight.w200,  // Peso fino — aspecto elegante
              height: 1.0,                   // Sin espacio extra entre líneas
            ),
          ),

          // CONDICIÓN TEXTUAL — "Partly cloudy", "Sunny", etc.
          Text(
            condition,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 20),

          // FILA DE INFORMACIÓN: humedad + viento
          // MainAxisAlignment.spaceEvenly: distribuye equitativamente
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _InfoChip(
                icon: Icons.water_drop,   // Gota de agua
                label: '$humidity%',      // "60%"
              ),
              _InfoChip(
                icon: Icons.air,           // Viento
                label: '${windSpeed.round()} km/h',  // "12 km/h"
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ÚLTIMA ACTUALIZACIÓN — texto pequeño al 50% de opacidad
          Text(
            'Updated: $lastUpdated',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

// _InfoChip — widget PRIVADO para mostrar un icono + texto (humedad, viento).
// El prefijo _ lo hace privado a este archivo — nadie fuera puede usarlo.
// mainAxisSize: MainAxisSize.min hace que el Row ocupe solo el espacio necesario
class _InfoChip extends StatelessWidget {
  final IconData icon;   // Icono (Icons.water_drop, Icons.air)
  final String label;     // Texto ("60%", "12 km/h")

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,  // Ocupa solo el ancho necesario
      children: [
        Icon(icon, size: 18, color: context.colors.primary),  // Icono en color primario
        const SizedBox(width: 6),
        Text(
          label,
          style: context.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
