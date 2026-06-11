import 'package:flutter_test/flutter_test.dart';
import 'package:clima_flutter/features/weather/data/models/weather_model.dart';
import 'package:clima_flutter/features/weather/domain/entities/weather.dart';
import '../../helpers/test_data.dart';

void main() {
  group('WeatherModel.fromJson', () {
    late WeatherModel model;

    setUp(() {
      model = WeatherModel.fromJson(mockWeatherJson);
    });

    test('parses location data correctly', () {
      expect(model.cityName, 'Madrid');
      expect(model.country, 'Spain');
    });

    test('parses current weather data correctly', () {
      expect(model.temperature, 22.0);
      expect(model.feelsLike, 20.5);
      expect(model.humidity, 45);
      expect(model.windSpeed, 12.6);
      expect(model.uvIndex, 6.0);
      expect(model.visibility, 10.0);
    });

    test('parses condition data correctly', () {
      expect(model.condition, 'Sunny');
      expect(model.description, 'Sunny');
      expect(model.iconUrl, startsWith('https://'));
      expect(model.iconUrl, contains('113.png'));
    });

    test('parses last updated time', () {
      expect(model.lastUpdated.year, 2026);
    });

    test('parses hourly forecast list', () {
      expect(model.hourlyForecast.length, greaterThan(0));
      expect(model.hourlyForecast.first.time, isA<DateTime>());
      expect(model.hourlyForecast.first.temperature, 22.0);
    });

    test('parses daily forecast list', () {
      expect(model.dailyForecast.length, 2);
      expect(model.dailyForecast.first.maxTemp, 28.0);
      expect(model.dailyForecast.first.minTemp, 15.0);
    });
  });

  group('WeatherModel null safety', () {
    test('handles missing fields with defaults', () {
      final minimal = WeatherModel.fromJson(mockMinimalWeatherJson);
      expect(minimal.cityName, 'Test');
      expect(minimal.temperature, 15.0);
      expect(minimal.hourlyForecast, isEmpty);
      expect(minimal.dailyForecast, isEmpty);
    });

    test('handles null values without crashing', () {
      final json = <String, dynamic>{
        'location': <String, dynamic>{},
        'current': <String, dynamic>{},
        'forecast': <String, dynamic>{'forecastday': []},
      };
      final model = WeatherModel.fromJson(json);
      expect(model.cityName, 'Unknown');
      expect(model.temperature, 0.0);
      expect(model.humidity, 0);
    });
  });

  group('WeatherModel.toEntity', () {
    test('converts to Weather entity correctly', () {
      final model = WeatherModel.fromJson(mockWeatherJson);
      final entity = model.toEntity();

      expect(entity, isA<Weather>());
      expect(entity.cityName, model.cityName);
      expect(entity.temperature, model.temperature);
      expect(entity.hourlyForecast.length, model.hourlyForecast.length);
      expect(entity.dailyForecast.length, model.dailyForecast.length);
    });

    test('entity retains all values', () {
      final entity =
          WeatherModel.fromJson(mockWeatherJson).toEntity();
      expect(entity.country, 'Spain');
      expect(entity.condition, 'Sunny');
      expect(entity.windSpeed, 12.6);
    });
  });

  group('WeatherModel.fromRawJson', () {
    test('parses raw JSON string', () {
      final rawJson = '''
      {
        "location": {"name": "Paris", "country": "France"},
        "current": {
          "temp_c": 18.0,
          "feelslike_c": 16.0,
          "condition": {"text": "Cloudy", "icon": "//cdn/116.png"},
          "humidity": 60,
          "wind_kph": 15.0,
          "uv": 3.0,
          "vis_km": 9.0,
          "last_updated": "2026-06-01 10:00"
        },
        "forecast": {"forecastday": []}
      }
      ''';
      final model = WeatherModel.fromRawJson(rawJson);
      expect(model.cityName, 'Paris');
      expect(model.temperature, 18.0);
    });
  });
}
