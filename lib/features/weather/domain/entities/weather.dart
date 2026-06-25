// weather.dart — ENTIDAD PRINCIPAL DEL CLIMA (CAPA DE DOMINIO)
// Esta es la clase que representa el concepto de "clima" en nuestra app.
// Pertenece a la capa de DOMINIO (la capa más interna de Clean Architecture).
// REGLA: el dominio NO importa nada de Flutter, HTTP, JSON ni bases de datos.
// Es Dart puro, sin dependencias externas (excepto Equatable para comparación).
// Si la API cambia, SOLO cambia la capa de datos (models), NUNCA esta entidad.

// Equatable: paquete que implementa == y hashCode automáticamente comparando
// todos los campos listados en props[]. Sin Equatable, dos objetos Weather
// con los mismos valores se considerarían DIFERENTES (porque Dart compara
// por referencia de memoria, no por valor)
import 'package:equatable/equatable.dart';

// Importa las sub-entidades de pronóstico (horario y diario)
import 'hourly_forecast.dart';
import 'daily_forecast.dart';

// Weather es la entidad principal — un objeto de dominio puro que representa
// el clima completo de una ciudad en un momento dado.
// Extiende Equatable para poder comparar dos instancias por su VALOR
class Weather extends Equatable {
  // --- CAMPOS DE LA ENTIDAD ---
  // Todos son final (inmutables) y required (obligatorios en el constructor)

  final String cityName;                    // Nombre de la ciudad (ej: "Bello")
  final String country;                     // País (ej: "Colombia")
  final double temperature;                 // Temperatura actual en °C
  // Getter: convierte la temperatura de Celsius a Fahrenheit.
  // Fórmula: (°C × 9/5) + 32 = °F. Ej: 25°C → (25×9/5)+32 = 77°F
  // Es un getter (no un campo) porque se CALCULA a partir de temperature.
  // Vive en la entidad de dominio porque es lógica de negocio pura (sin IO, sin HTTP)
  double get temperatureFahrenheit => (temperature * 9 / 5) + 32;
  final double feelsLike;                   // Sensación térmica en °C
  final String condition;                   // Condición textual (ej: "Partly cloudy")
  final String iconUrl;                     // URL del icono del clima
  final int humidity;                       // Humedad relativa (0-100%)
  final double windSpeed;                   // Velocidad del viento en km/h
  final double uvIndex;                     // Índice UV (0-11+)
  final double visibility;                  // Visibilidad en km
  final String description;                 // Descripción textual (igual a condition)
  final List<HourlyForecast> hourlyForecast;  // Pronóstico hora por hora (próximas ~48h)
  final List<DailyForecast> dailyForecast;    // Pronóstico día por día (7 días)
  final DateTime lastUpdated;               // Momento de la última actualización

  // Constructor constante con parámetros nombrados.
  // "required" obliga al llamante a proporcionar cada campo.
  // "const" permite crear instancias en tiempo de compilación (mejor performance)
  const Weather({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.condition,
    required this.iconUrl,
    required this.humidity,
    required this.windSpeed,
    required this.uvIndex,
    required this.visibility,
    required this.description,
    this.hourlyForecast = const [],   // Por defecto lista vacía (evita null)
    this.dailyForecast = const [],    // Por defecto lista vacía (evita null)
    required this.lastUpdated,
  });

  // props — lista de todos los campos que Equatable usa para comparar.
  // Dos instancias de Weather son "iguales" si TODOS estos campos coinciden.
  // Si cambia la temperatura pero no la ciudad, se consideran diferentes objetos.
  // Es útil para que Riverpod detecte cambios y reconstruya la UI
  @override
  List<Object?> get props => [
        cityName,
        country,
        temperature,
        feelsLike,
        condition,
        iconUrl,
        humidity,
        windSpeed,
        uvIndex,
        visibility,
        description,
        hourlyForecast,  // Las listas se comparan elemento por elemento
        dailyForecast,   // porque HourlyForecast y DailyForecast también extienden Equatable
        lastUpdated,
      ];
}
