import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:http/http.dart' as http;
import 'package:clima_flutter/features/weather/data/datasources/weather_remote_datasource.dart';
import '../../helpers/test_data.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late WeatherRemoteDatasource datasource;
  late MockHttpClient mockClient;

  setUpAll(() {
    registerFallbackValue(Uri.parse('https://api.weatherapi.com'));
  });

  setUp(() {
    mockClient = MockHttpClient();
    datasource = WeatherRemoteDatasource(client: mockClient);
  });

  group('fetchWeather', () {
    test('returns WeatherModel on successful 200 response', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response(jsonEncode(mockWeatherJson), 200),
      );

      final result = await datasource.fetchWeather('Madrid');

      expect(result.cityName, 'Madrid');
      expect(result.temperature, 22.0);
    });

    test('throws WeatherApiException on 404', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response(jsonEncode(mockErrorJson), 404),
      );

      expect(
        () => datasource.fetchWeather('Nowhere'),
        throwsA(isA<WeatherApiException>()),
      );
    });

    test('throws WeatherApiException on 403 (bad key)', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response(jsonEncode(mockErrorJson), 403),
      );

      expect(
        () => datasource.fetchWeather('Madrid'),
        throwsA(isA<WeatherApiException>()),
      );
    });

    test('throws WeatherApiException on network error', () async {
      when(() => mockClient.get(any())).thenThrow(
        http.ClientException('Connection refused'),
      );

      expect(
        () => datasource.fetchWeather('Madrid'),
        throwsA(isA<WeatherApiException>()),
      );
    });

    test('throws WeatherApiException on timeout', () async {
      when(() => mockClient.get(any())).thenThrow(
        http.ClientException('Connection timed out'),
      );

      expect(
        () => datasource.fetchWeather('Madrid'),
        throwsA(isA<WeatherApiException>()),
      );
    });

    test('includes city parameter in request URL', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response(jsonEncode(mockMinimalWeatherJson), 200),
      );

      await datasource.fetchWeather('London');

      final captured = verify(() => mockClient.get(captureAny()))
          .captured
          .single as Uri;
      expect(captured.toString(), contains('q=London'));
    });

    test('handles empty forecast gracefully', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response(jsonEncode(mockMinimalWeatherJson), 200),
      );

      final result = await datasource.fetchWeather('Test');

      expect(result.hourlyForecast, isEmpty);
      expect(result.dailyForecast, isEmpty);
    });
  });

  group('searchCities', () {
    test('returns list of CitySearchResult on success', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response(jsonEncode(mockSearchResults), 200),
      );

      final results = await datasource.searchCities('Madrid');

      expect(results.length, 2);
      expect(results.first.name, 'Madrid');
      expect(results.first.country, 'Spain');
    });

    test('returns empty list for short query (< 2 chars)', () async {
      final results = await datasource.searchCities('M');

      expect(results, isEmpty);
      verifyNever(() => mockClient.get(any()));
    });

    test('returns empty list on API error', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response('[]', 200),
      );

      final results = await datasource.searchCities('Madrid');

      expect(results, isEmpty);
    });

    test('throws on network error during search', () async {
      when(() => mockClient.get(any())).thenThrow(
        http.ClientException('No internet'),
      );

      expect(
        () => datasource.searchCities('Madrid'),
        throwsA(isA<WeatherApiException>()),
      );
    });
  });
}
