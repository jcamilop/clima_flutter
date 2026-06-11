import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:clima_flutter/features/weather/domain/entities/weather.dart';
import 'package:clima_flutter/features/weather/domain/repositories/weather_repository.dart';
import 'package:clima_flutter/features/weather/domain/usecases/get_weather.dart';

class MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  late GetWeather useCase;
  late MockWeatherRepository mockRepository;

  setUp(() {
    mockRepository = MockWeatherRepository();
    useCase = GetWeather(mockRepository);
  });

  final testWeather = Weather(
    cityName: 'Madrid',
    country: 'Spain',
    temperature: 22.0,
    feelsLike: 20.0,
    condition: 'Sunny',
    iconUrl: 'https://cdn.weatherapi.com/icon.png',
    humidity: 45,
    windSpeed: 12.0,
    uvIndex: 5.0,
    visibility: 10.0,
    description: 'Sunny',
    lastUpdated: DateTime(2026, 5, 27, 15, 0),
  );

  group('GetWeather', () {
    test('calls repository with trimmed city name', () async {
      when(() => mockRepository.getWeather(any()))
          .thenAnswer((_) async => testWeather);

      await useCase('  Madrid  ');

      verify(() => mockRepository.getWeather('Madrid')).called(1);
    });

    test('returns weather data from repository', () async {
      when(() => mockRepository.getWeather(any()))
          .thenAnswer((_) async => testWeather);

      final result = await useCase('Madrid');

      expect(result, equals(testWeather));
    });

    test('throws ArgumentError when city name is empty', () async {
      expect(
        () => useCase(''),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('throws ArgumentError when city name is only whitespace', () async {
      expect(
        () => useCase('   '),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('propagates repository exceptions', () async {
      when(() => mockRepository.getWeather(any()))
          .thenThrow(Exception('API error'));

      expect(
        () => useCase('Madrid'),
        throwsA(isA<Exception>()),
      );
    });
  });
}
