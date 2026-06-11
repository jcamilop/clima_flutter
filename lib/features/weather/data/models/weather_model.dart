// weather_model.dart — MODELO DE CLIMA (CAPA DE DATOS / JSON)
// Esta es la capa que TRADUCE entre el JSON de la API y las entidades de dominio.
// Mientras que Weather (domain) es pure Dart sin dependencias, WeatherModel
// SABE de JSON: tiene fromJson() para crear el modelo desde un Map<String, dynamic>
// y toEntity() para convertirlo a la entidad pura del dominio.
// Separación de responsabilidades:
//   - Model: conoce JSON, puede tener lógica de parseo "fea"
//   - Entity: Dart puro, nunca toca JSON ni HTTP

import 'dart:convert';  // Para jsonDecode() — convertir string JSON en objetos Dart
import 'package:clima_flutter/features/weather/domain/entities/weather.dart';
import 'package:clima_flutter/features/weather/domain/entities/hourly_forecast.dart';
import 'package:clima_flutter/features/weather/domain/entities/daily_forecast.dart';

// WeatherModel — igual que Weather pero con capacidades de parseo JSON.
// Tiene los mismos campos que Weather, pero las listas son de modelos (no entidades).
// Esto permite que WeatherModel.fromJson() cree listas de HourlyForecastModel
// que luego toEntity() convierte a HourlyForecast (entidad pura)
class WeatherModel {
  // --- MISMOS CAMPOS QUE WEATHER (ENTIDAD) ---
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final String condition;
  final String iconUrl;
  final int humidity;
  final double windSpeed;
  final double uvIndex;
  final double visibility;
  final String description;
  // DIFERENCIA: aquí usamos List<HourlyForecastModel> NO List<HourlyForecast>
  // porque los modelos saben de JSON y las entidades no
  final List<HourlyForecastModel> hourlyForecast;
  final List<DailyForecastModel> dailyForecast;
  final DateTime lastUpdated;

  const WeatherModel({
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
    this.hourlyForecast = const [],
    this.dailyForecast = const [],
    required this.lastUpdated,
  });

  // fromRawJson() — PARTE DE UN STRING JSON CRUDO (respuesta HTTP completa).
  // Recibe el body de la respuesta HTTP como string y lo parsea.
  // Útil para tests: puedes pasar un JSON directo sin tener que decodificarlo antes
  factory WeatherModel.fromRawJson(String rawJson) {
    // jsonDecode convierte el string JSON en objetos Dart (Map, List, String, num...)
    // El "as Map<String, dynamic>" es un casteo: le decimos a Dart que confíe que es un mapa
    return WeatherModel.fromJson(jsonDecode(rawJson) as Map<String, dynamic>);
  }

  // fromJson() — CONSTRUCTOR FACTORY que parsea el JSON de la API.
  // "factory" significa que NO siempre crea una instancia nueva (aunque aquí sí).
  // Recibe un Map<String, dynamic> — el JSON ya decodificado.
  // La estructura del JSON de WeatherAPI es:
  // {
  //   "location": { "name": "Bello", "country": "Colombia", ... },
  //   "current": { "temp_c": 25.0, "humidity": 60, "condition": {...}, ... },
  //   "forecast": { "forecastday": [ { "date": "...", "day": {...}, "hour": [...] } ] }
  // }
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    // Extrae el objeto "location" del JSON. El operador ?? {} dice:
    // "si location es null, usa un mapa vacío" — así evitamos NullPointerException
    final location = (json['location'] as Map<String, dynamic>?) ?? {};

    // Extrae el objeto "current" del JSON (datos del momento actual)
    final current = (json['current'] as Map<String, dynamic>?) ?? {};

    // Extrae el objeto "condition" de DENTRO de "current" (anidado)
    final conditionJson =
        (current['condition'] as Map<String, dynamic>?) ?? {};

    // Extrae el objeto "forecast" que contiene los arrays de días y horas
    final forecast = json['forecast'] as Map<String, dynamic>?;

    // Extrae el array "forecastday" de DENTRO de "forecast".
    // forecast?['forecastday'] usa el operador ?. (null-aware): si forecast es null,
    // toda la expresión devuelve null sin lanzar error
    final forecastDays =
        forecast?['forecastday'] as List<dynamic>? ?? [];

    // Convierte CADA día del array forecastDays en un DailyForecastModel
    // .map() transforma cada elemento
    // .toList() materializa la transformación en una lista concreta
    final dailyList = forecastDays
        .map((day) => DailyForecastModel.fromJson(day as Map<String, dynamic>))
        .toList();

    // Convierte las horas de TODOS los días en una sola lista plana.
    // .expand() es como map pero aplana: cada día produce ~24 horas,
    // y expand las une en una sola lista de ~168 elementos (24h × 7días)
    final hourlyList = forecastDays
        .expand((day) {
          // Para cada día, extrae el array "hour" que contiene 24 objetos de hora
          final hours = (day as Map<String, dynamic>)['hour'] as List<dynamic>;
          // Convierte cada hora en HourlyForecastModel
          return hours
              .map((hour) =>
                  HourlyForecastModel.fromJson(hour as Map<String, dynamic>));
        })
        .toList();

    // La API devuelve last_updated como string ISO "2026-06-10 20:31"
    // Si el string es vacío o inválido, usamos DateTime.now() como fallback
    final lastUpdatedStr = current['last_updated'] as String? ?? '';
    final parsedDate = lastUpdatedStr.isNotEmpty
        ? DateTime.tryParse(lastUpdatedStr) ?? DateTime.now()
        : DateTime.now();

    // Retorna el WeatherModel con todos los campos parseados
    return WeatherModel(
      cityName: location['name'] as String? ?? 'Unknown',
      country: location['country'] as String? ?? '',
      temperature: (current['temp_c'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (current['feelslike_c'] as num?)?.toDouble() ?? 0.0,
      condition: conditionJson['text'] as String? ?? 'Clear',
      // La API devuelve iconos como "//cdn.weatherapi.com/weather/64x64/day/113.png"
      // Necesitamos agregar "https:" al inicio para que funcione como URL completa
      iconUrl: 'https:${conditionJson['icon'] as String? ?? ''}',
      humidity: current['humidity'] as int? ?? 0,
      windSpeed: (current['wind_kph'] as num?)?.toDouble() ?? 0.0,
      uvIndex: (current['uv'] as num?)?.toDouble() ?? 0.0,
      visibility: (current['vis_km'] as num?)?.toDouble() ?? 0.0,
      description: conditionJson['text'] as String? ?? 'Clear',
      hourlyForecast: hourlyList,
      dailyForecast: dailyList,
      lastUpdated: parsedDate,
    );
  }

  // toEntity() — CONVIERTE este MODELO en una ENTIDAD de dominio pura.
  // Este es el puente entre la capa de datos y la capa de dominio.
  // Cada modelo HourlyForecastModel se convierte a HourlyForecast via .toEntity()
  Weather toEntity() {
    return Weather(
      cityName: cityName,
      country: country,
      temperature: temperature,
      feelsLike: feelsLike,
      condition: condition,
      iconUrl: iconUrl,
      humidity: humidity,
      windSpeed: windSpeed,
      uvIndex: uvIndex,
      visibility: visibility,
      description: description,
      // .map(h => h.toEntity()) convierte cada modelo en su entidad correspondiente
      hourlyForecast: hourlyForecast.map((h) => h.toEntity()).toList(),
      dailyForecast: dailyForecast.map((d) => d.toEntity()).toList(),
      lastUpdated: lastUpdated,
    );
  }
}

// HourlyForecastModel — VERSIÓN "CONSCIENTE DE JSON" de HourlyForecast
// Mismos campos que la entidad, pero con fromJson() para parsear la API
class HourlyForecastModel {
  final DateTime time;
  final double temperature;
  final String condition;
  final String iconUrl;
  final double windSpeed;
  final int humidity;

  const HourlyForecastModel({
    required this.time,
    required this.temperature,
    required this.condition,
    required this.iconUrl,
    required this.windSpeed,
    required this.humidity,
  });

  // fromJson() — Parsea el objeto "hour" de la API (uno por hora).
  // Estructura del JSON de cada hora:
  // { "time": "2026-06-10 14:00", "temp_c": 27.0, "condition": {...}, "wind_kph": 12, "humidity": 55 }
  factory HourlyForecastModel.fromJson(Map<String, dynamic> json) {
    // "condition" está anidado dentro de cada hora
    final conditionJson = json['condition'] as Map<String, dynamic>;

    return HourlyForecastModel(
      // La API devuelve "time" como string "2026-06-10 14:00"
      time: DateTime.parse(json['time'] as String),
      temperature: (json['temp_c'] as num?)?.toDouble() ?? 0.0,
      condition: conditionJson['text'] as String? ?? '',
      iconUrl: 'https:${conditionJson['icon'] as String? ?? ''}',
      windSpeed: (json['wind_kph'] as num?)?.toDouble() ?? 0.0,
      humidity: json['humidity'] as int? ?? 0,
    );
  }

  // toEntity() — Convierte a HourlyForecast (entidad de dominio pura)
  HourlyForecast toEntity() {
    return HourlyForecast(
      time: time,
      temperature: temperature,
      condition: condition,
      iconUrl: iconUrl,
      windSpeed: windSpeed,
      humidity: humidity,
    );
  }
}

// DailyForecastModel — VERSIÓN "CONSCIENTE DE JSON" de DailyForecast
class DailyForecastModel {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final String condition;
  final String iconUrl;
  final double windSpeed;
  final int humidity;
  final double uvIndex;

  const DailyForecastModel({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.condition,
    required this.iconUrl,
    required this.windSpeed,
    required this.humidity,
    required this.uvIndex,
  });

  // fromJson() — Parsea el objeto "forecastday" (un día completo).
  // Estructura del JSON:
  // { "date": "2026-06-10", "day": { "maxtemp_c": 27.0, "mintemp_c": 18.0, "condition": {...}, "maxwind_kph": 15, "avghumidity": 60, "uv": 7 } }
  factory DailyForecastModel.fromJson(Map<String, dynamic> json) {
    // "day" contiene los datos agregados del día
    final day = json['day'] as Map<String, dynamic>;
    final conditionJson = day['condition'] as Map<String, dynamic>;

    return DailyForecastModel(
      // "date" viene como string ISO "2026-06-10"
      date: DateTime.parse(json['date'] as String),
      maxTemp: (day['maxtemp_c'] as num?)?.toDouble() ?? 0.0,
      minTemp: (day['mintemp_c'] as num?)?.toDouble() ?? 0.0,
      condition: conditionJson['text'] as String? ?? '',
      iconUrl: 'https:${conditionJson['icon'] as String? ?? ''}',
      windSpeed: (day['maxwind_kph'] as num?)?.toDouble() ?? 0.0,
      humidity: day['avghumidity'] as int? ?? 0,
      uvIndex: (day['uv'] as num?)?.toDouble() ?? 0.0,
    );
  }

  // toEntity() — Convierte a DailyForecast (entidad de dominio pura)
  DailyForecast toEntity() {
    return DailyForecast(
      date: date,
      maxTemp: maxTemp,
      minTemp: minTemp,
      condition: condition,
      iconUrl: iconUrl,
      windSpeed: windSpeed,
      humidity: humidity,
      uvIndex: uvIndex,
    );
  }
}
