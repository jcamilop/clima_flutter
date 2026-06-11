// weekly_forecast.dart — PRONÓSTICO SEMANAL (LISTA VERTICAL CON BARRAS DE TEMPERATURA)
// Muestra el pronóstico para los próximos 7 días en una lista vertical.
// Cada fila (día) incluye:
//   - Nombre del día ("Today" o "Mon", "Tue"...)
//   - Icono del clima
//   - Condición textual
//   - Temperatura mínima
//   - Barra de temperatura personalizada (normalizada entre -10°C y 30°C)
//   - Temperatura máxima

import 'package:flutter/material.dart';

// Extensiones de contexto (textTheme, colors) y datetime (formattedShortDay)
import 'package:clima_flutter/shared/extensions/context_extensions.dart';
import 'package:clima_flutter/shared/extensions/datetime_extensions.dart';

// Entidad de dominio DailyForecast
import 'package:clima_flutter/features/weather/domain/entities/daily_forecast.dart';

// GlassCard para el efecto de vidrio
import 'glass_card.dart';

// WeeklyForecastWidget — lista vertical de 7 días con barras de temperatura
class WeeklyForecastWidget extends StatelessWidget {
  final List<DailyForecast> forecasts;  // Lista de 7 pronósticos diarios

  const WeeklyForecastWidget({super.key, required this.forecasts});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ENCABEZADO: icono de calendario + título "7-Day Forecast"
          Row(
            children: [
              Icon(Icons.calendar_month, size: 18, color: context.colors.primary),
              const SizedBox(width: 8),
              Text(
                '7-Day Forecast',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // MAPEA cada día a un _DailyRow (fila individual).
          // El operador "..." (spread) expande la lista de widgets dentro del Column
          ...forecasts.map((day) => _DailyRow(forecast: day)),
        ],
      ),
    );
  }
}

// _DailyRow — FILA INDIVIDUAL para un día del pronóstico semanal.
// Widget privado (solo se usa aquí).
// Contiene el nombre del día, icono, condición, temp mín, barra, temp máx
class _DailyRow extends StatelessWidget {
  final DailyForecast forecast;  // Pronóstico de un día específico

  const _DailyRow({required this.forecast});

  @override
  Widget build(BuildContext context) {
    // Determina si este día es HOY (comparando el día del mes)
    final isToday = forecast.date.day == DateTime.now().day;

    // Nombre del día: "Today" si es hoy, "Mon"/"Tue"/etc. si no
    final dayName = isToday ? 'Today' : forecast.date.formattedShortDay;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),  // Espaciado vertical entre filas
      child: Row(
        children: [
          // NOMBRE DEL DÍA — ancho fijo 48px para alinear verticalmente.
          // Si es hoy, se resalta con fontWeight: w700 y color primario
          SizedBox(
            width: 48,
            child: Text(
              dayName,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                color: isToday ? context.colors.primary : null,
              ),
            ),
          ),

          const SizedBox(width: 8),

          // ICONO DEL CLIMA — 28x28 desde la API
          Image.network(
            forecast.iconUrl,
            width: 28,
            height: 28,
            errorBuilder: (_, _, _) => const Icon(Icons.cloud, size: 22),
          ),

          const SizedBox(width: 8),

          // CONDICIÓN TEXTUAL — ocupa el espacio restante (Expanded).
          // overflow: TextOverflow.ellipsis — si el texto es muy largo, pone "..."
          Expanded(
            child: Text(
              forecast.condition,
              style: context.textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          const SizedBox(width: 12),

          // TEMPERATURA MÍNIMA — "18°" al 50% de opacidad (menos énfasis)
          Text(
            '${forecast.minTemp.round()}°',
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.5),
            ),
          ),

          const SizedBox(width: 8),

          // BARRA DE TEMPERATURA PERSONALIZADA — representa el RANGO del día.
          // Es un Container con LayoutBuilder que calcula la posición y ancho
          // de la barra basándose en las temperaturas normalizadas entre -10°C y 30°C.
          // La barra muestra qué TANTO del rango general cubre este día
          Container(
            width: 60,       // Ancho fijo de la barra
            height: 4,        // Altura delgada
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: context.colors.surfaceContainerHighest,  // Fondo de la barra (vacía)
            ),
            child: LayoutBuilder(
              // LayoutBuilder — nos da constraints.maxWidth (ancho disponible = 60px)
              builder: (context, constraints) {
                // Normalización: mapeamos el rango de temperatura [-10°C, 30°C] a [0.0, 1.0]
                // Fórmula: (temp + 10) / 40
                // Ej: 20°C → (20+10)/40 = 0.75,  -5°C → (-5+10)/40 = 0.125
                final min = forecast.minTemp;
                final max = forecast.maxTemp;
                final normalisedMin = ((min + 10) / 40).clamp(0.0, 1.0);
                final normalisedMax = ((max + 10) / 40).clamp(0.0, 1.0);

                // left: cuántos píxeles desde la izquierda empieza la barra
                final left = normalisedMin * constraints.maxWidth;

                // width: cuántos píxeles de ancho tiene la barra
                final width = (normalisedMax - normalisedMin) * constraints.maxWidth;

                return Container(
                  margin: EdgeInsets.only(left: left),  // Empuja la barra a su posición
                  width: width.clamp(20, constraints.maxWidth),  // Mínimo 20px para visibilidad
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: LinearGradient(
                      colors: [
                        context.colors.primary.withValues(alpha: 0.6),  // Color más claro
                        context.colors.primary,                        // Color sólido
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(width: 8),

          // TEMPERATURA MÁXIMA — ancho fijo 36px, alineada a la derecha, con negrita
          SizedBox(
            width: 36,
            child: Text(
              '${forecast.maxTemp.round()}°',
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
