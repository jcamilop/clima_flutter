// hourly_forecast.dart — ENTIDAD DE PRONÓSTICO POR HORA (CAPA DE DOMINIO)
// Representa el pronóstico del clima para una hora específica del día.
// Es una entidad pura de dominio: NO tiene lógica de JSON, HTTP ni Flutter.
// Solo contiene datos inmutables y la configuración de comparación (Equatable).

// Equatable: permite comparar dos instancias por su VALOR en vez de por referencia.
// Sin esto, dos HourlyForecast con la misma hora y temperatura serían "diferentes"
// para Dart, lo que causaría reconstrucciones innecesarias en la UI
import 'package:equatable/equatable.dart';

// HourlyForecast representa el clima en un MOMENTO específico del día (una hora).
// Ejemplo: las 14:00 hrs del 10 de Junio, 25°C, Soleado, etc.
// Extiende Equatable para comparación por valor
class HourlyForecast extends Equatable {
  final DateTime time;          // Fecha y hora exacta (ej: 2026-06-10 14:00)
  final double temperature;     // Temperatura en °C para esa hora
  final String condition;       // Condición textual (ej: "Sunny")
  final String iconUrl;         // URL del icono del clima para esa hora
  final double windSpeed;       // Velocidad del viento en km/h
  final int humidity;           // Humedad relativa porcentual

  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.condition,
    required this.iconUrl,
    required this.windSpeed,
    required this.humidity,
  });

  // props — Equatable usa esta lista para implementar == y hashCode.
  // Dos instancias son iguales si tienen los mismos valores en todos estos campos
  @override
  List<Object?> get props => [
        time,
        temperature,
        condition,
        iconUrl,
        windSpeed,
        humidity,
      ];
}
