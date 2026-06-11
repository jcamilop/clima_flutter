// daily_forecast.dart — ENTIDAD DE PRONÓSTICO DIARIO (CAPA DE DOMINIO)
// Representa el pronóstico del clima para un DÍA completo (no una hora).
// Incluye temperaturas máxima/mínima, condición promedio, viento, humedad, UV.
// Es una entidad de dominio pura: Dart sin dependencias externas (excepto Equatable).

// Equatable: implementa == y hashCode automáticamente basado en los campos de props[]
import 'package:equatable/equatable.dart';

// DailyForecast representa un día completo de pronóstico.
// A diferencia de HourlyForecast (que es un momento puntual), aquí tenemos
// el rango de temperaturas esperado para todo el día (maxTemp, minTemp)
class DailyForecast extends Equatable {
  final DateTime date;          // Fecha del día (sin hora — solo año/mes/día)
  final double maxTemp;         // Temperatura máxima esperada del día en °C
  final double minTemp;         // Temperatura mínima esperada del día en °C
  final String condition;       // Condición general del día (ej: "Rain")
  final String iconUrl;         // URL del icono representativo del día
  final double windSpeed;       // Velocidad máxima del viento en km/h
  final int humidity;           // Humedad promedio del día (0-100%)
  final double uvIndex;         // Índice UV máximo esperado

  const DailyForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.condition,
    required this.iconUrl,
    required this.windSpeed,
    required this.humidity,
    required this.uvIndex,
  });

  // props — lista de campos para la comparación por valor de Equatable
  @override
  List<Object?> get props => [
        date,
        maxTemp,
        minTemp,
        condition,
        iconUrl,
        windSpeed,
        humidity,
        uvIndex,
      ];
}
