// weather_remote_datasource.dart — FUENTE DE DATOS REMOTA (API HTTP)
// Esta clase es el ÚNICO lugar que hace llamadas HTTP a WeatherAPI.com.
// Responsabilidades:
//   1. Construir URLs correctas con API key y parámetros
//   2. Ejecutar peticiones GET con timeout
//   3. Manejar errores HTTP, de red y de parseo
//   4. Devolver modelos (no entidades) — la conversión la hace el repositorio
// ​
// NO debe:
//   - Tocar la UI (ni widgets, ni context, ni navigation)
//   - Tener lógica de negocio (validaciones, cálculos)
//   - Cachear datos (esa es responsabilidad de otra capa)

import 'dart:convert';  // jsonDecode — convierte string HTTP body en objetos Dart
import 'package:http/http.dart' as http;  // Paquete HTTP para peticiones web
import 'package:clima_flutter/config/constants/app_constants.dart';  // URL, API key, timeout
import 'package:clima_flutter/features/weather/data/models/weather_model.dart';  // Modelos a devolver
import 'package:clima_flutter/features/weather/data/models/weather_message_model.dart';  // Modelo del mensaje API
import 'package:clima_flutter/shared/services/logger_service.dart';  // Logging estructurado

// WeatherApiException — EXCEPCIÓN PERSONALIZADA para errores de la API del clima.
// Implementa la interfaz Exception de Dart.
// Ventaja sobre usar Exception genérica: podemos diferenciar errores de API
// de errores de red, de parseo, etc. en el catch
class WeatherApiException implements Exception {
  final String message;      // Mensaje descriptivo del error
  final int? statusCode;     // Código HTTP (404, 403, 500, null si es error de red)

  const WeatherApiException(this.message, {this.statusCode});

  // toString() — Cómo se imprime esta excepción en logs y en la UI.
  // Dart llama a toString() automáticamente cuando se muestra un error
  @override
  String toString() => 'WeatherApiException: $message (status: $statusCode)';
}

// CitySearchResult — MODELO para resultados de búsqueda de ciudades.
// NO es una entidad de dominio porque solo existe en el contexto de la API.
// Se usa para mostrar la lista de ciudades encontradas y extraer lat,lon
class CitySearchResult {
  final String name;       // Nombre de la ciudad (ej: "Bello")
  final String region;     // Región/estado (ej: "Antioquia")
  final String country;    // País (ej: "Colombia")
  final double lat;        // Latitud (ej: 6.33)
  final double lon;        // Longitud (ej: -75.56)
  final String url;        // URL interna de WeatherAPI (no usada actualmente)

  const CitySearchResult({
    required this.name,
    required this.region,
    required this.country,
    required this.lat,
    required this.lon,
    required this.url,
  });

  // Getter: nombre legible para mostrar en la lista de resultados
  // Ej: "Bello, Colombia" o "Madrid, Comunidad de Madrid, España"
  String get displayName => '$name, $country';

  // fromJson — Parsea el JSON de /search.json de WeatherAPI
  // Cada resultado tiene: { "name": "...", "region": "...", "country": "...", "lat": ..., "lon": ..., "url": "..." }
  factory CitySearchResult.fromJson(Map<String, dynamic> json) {
    return CitySearchResult(
      name: json['name'] as String? ?? '',
      region: json['region'] as String? ?? '',
      country: json['country'] as String? ?? '',
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lon: (json['lon'] as num?)?.toDouble() ?? 0.0,
      url: json['url'] as String? ?? '',
    );
  }
}

// WeatherRemoteDatasource — CLASE PRINCIPAL QUE HABLA CON LA API
class WeatherRemoteDatasource {
  // Cliente HTTP inyectado (no creado internamente).
  // Esto permite:
  //   1. Mockear el cliente en tests (con mocktail)
  //   2. Compartir configuración (timeouts, headers)
  //   3. Cerrar todas las conexiones con dispose()
  final http.Client _client;

  // Constructor con inyección de dependencia.
  // Si no se pasa un cliente, crea uno nuevo (http.Client()).
  // El parámetro opcional permite tests: WeatherRemoteDatasource(client: MockClient())
  WeatherRemoteDatasource({http.Client? client})
      : _client = client ?? http.Client();

  // fetchWeather() — OBTIENE el clima actual + pronóstico de 7 días para una ciudad.
  // Parámetro: city — puede ser nombre ("Bello"), coordenadas ("6.33,-75.56") o "auto:ip"
  // Retorna: Future<WeatherModel> — el modelo completo parseado
  // Lanza: WeatherApiException si algo sale mal
  Future<WeatherModel> fetchWeather(String city) async {
    // Construye la URL usando interpolación de strings Dart ($variable)
    // Endpoint: /forecast.json
    // Parámetros:
    //   key=API_KEY  (obligatorio — identifica la cuenta)
    //   q=ciudad     (obligatorio — qué ciudad consultar)
    //   days=7       (opcional — cuántos días de pronóstico)
    //   aqi=no       (opcional — no necesitamos calidad del aire)
    //   alerts=no    (opcional — no necesitamos alertas meteorológicas)
    final uri = Uri.parse(
      '${AppConstants.baseUrl}/forecast.json'
      '?key=${AppConstants.apiKey}'
      '&q=$city'
      '&days=7'
      '&aqi=no'
      '&alerts=no',
    );

    // Log de la petición — útil para depuración
    AppLogger.api('/forecast.json?q=$city', 'GET');

    try {
      // EJECUTA LA PETICIÓN HTTP GET con timeout.
      // await: espera a que el servidor responda (sin bloquear el hilo principal)
      // .timeout(): si pasa más de AppConstants.httpTimeout (15s), lanza TimeoutException
      final response = await _client.get(uri).timeout(AppConstants.httpTimeout);

      // HTTP 200 OK — la API respondió correctamente
      if (response.statusCode == 200) {
        AppLogger.info('Weather data fetched for "$city"');

        // Convierte el body (String JSON) en un Map Dart
        final json = jsonDecode(response.body) as Map<String, dynamic>;

        // WeatherModel.fromJson() parsea el mapa y devuelve el modelo completo
        return WeatherModel.fromJson(json);
      }

      // Cualquier otro código HTTP (404, 403, 500, etc.)
      // Extrae el mensaje de error del body de la respuesta
      final errorBody = _parseErrorBody(response.body);
      AppLogger.error(
        'API error for "$city": $errorBody',
        response.statusCode,
      );
      throw WeatherApiException(errorBody, statusCode: response.statusCode);
    } on WeatherApiException {
      // Si ya es una WeatherApiException, la RELANZA (no la envolvemos otra vez)
      rethrow;
    } on http.ClientException catch (e) {
      // Error de RED: no hay internet, DNS no resuelve, conexión rechazada, etc.
      AppLogger.error('Network error for "$city"', e);
      throw const WeatherApiException(
        'No internet connection. Please check your network.',
      );
    } on FormatException catch (e) {
      // Error de PARSEO: el servidor devolvió algo que no es JSON válido
      AppLogger.error('Invalid JSON for "$city"', e);
      throw const WeatherApiException(
        'Invalid response format from server.',
      );
    }
    // NOTA: TimeoutException NO se captura aquí — se propaga como error no manejado
    // (Riverpod lo captura y lo muestra como AsyncError en la UI)
  }

  // searchCities() — BUSCA ciudades por nombre.
  // Parámetro: query — texto parcial del nombre de ciudad (mínimo 2 caracteres)
  // Retorna: List<CitySearchResult> — lista de ciudades encontradas (vacía si no hay)
  // Lanza: WeatherApiException solo si hay error de RED
  Future<List<CitySearchResult>> searchCities(String query) async {
    // VALIDACIÓN RÁPIDA: si el query tiene menos de 2 caracteres, no buscamos.
    // Evita llamadas innecesarias a la API mientras el usuario escribe "M" o "Ma"
    if (query.trim().length < 2) return [];

    // Construye la URL para el endpoint de búsqueda
    final uri = Uri.parse(
      '${AppConstants.baseUrl}/search.json'
      '?key=${AppConstants.apiKey}'
      '&q=$query',
    );

    AppLogger.api('/search.json?q=$query', 'GET');

    try {
      final response = await _client.get(uri).timeout(AppConstants.httpTimeout);

      if (response.statusCode == 200) {
        // /search.json devuelve un ARRAY (lista), no un objeto
        final list = jsonDecode(response.body) as List<dynamic>;
        AppLogger.info('Found ${list.length} cities for "$query"');

        // Convierte cada elemento del array en un CitySearchResult
        return list
            .map((item) =>
                CitySearchResult.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      // Si la API devuelve error en búsqueda, solo logueamos y devolvemos vacío
      // (no lanzamos excepción — la búsqueda no es crítica)
      AppLogger.warning('Search for "$query" returned ${response.statusCode}');
      return [];
    } on http.ClientException catch (e) {
      AppLogger.error('Network error searching "$query"', e);
      throw const WeatherApiException(
        'No internet connection. Please check your network.',
      );
    }
  }

  // fetchWeatherMessage() — OBTIENE un mensaje aleatorio del clima con HASTA 3 INTENTOS.
  // La API externa devuelve mensajes con un flag show (true/false).
  // Estadísticamente, ~40% de las respuestas tienen show=true y ~60% show=false.
  // Este método reintenta hasta 3 veces para maximizar la probabilidad de obtener
  // un mensaje útil (show=true).
  // Probabilidad de éxito después de 3 intentos: ~1 - (0.6^3) ≈ 78%
  // Retorna: Future<WeatherMessageModel> — show y value del mensaje
  // Si después de 3 intentos sigue sin show=true, devuelve WeatherMessageModel vacío
  Future<WeatherMessageModel> fetchWeatherMessage() async {
    // Loop de reintentos: hasta 3 intentos
    for (int i = 0; i < 3; i++) {
      try {
        AppLogger.api('/weather-message (attempt ${i + 1}/3)', 'GET');

        final uri = Uri.parse(AppConstants.weatherMessageUrl);
        final response =
            await _client.get(uri).timeout(AppConstants.httpTimeout);

        if (response.statusCode == 200) {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          final model = WeatherMessageModel.fromJson(json);

          // Si el mensaje tiene show=true, lo devolvemos inmediatamente
          if (model.show) {
            AppLogger.info(
              'Weather message fetched successfully (attempt ${i + 1})',
            );
            return model;
          }

          // show=false: logueamos y reintentamos
          AppLogger.warning(
            'Weather message show=false on attempt ${i + 1}, retrying...',
          );
        } else {
          AppLogger.warning(
            'Weather message API returned ${response.statusCode} on attempt ${i + 1}',
          );
        }
      } on http.ClientException catch (e) {
        AppLogger.error(
          'Network error fetching weather message (attempt ${i + 1})',
          e,
        );
      } on FormatException catch (e) {
        AppLogger.error(
          'Invalid JSON for weather message (attempt ${i + 1})',
          e,
        );
      }
      // TimeoutException NO se captura — se propaga al provider
      // que lo muestra como AsyncError en la UI
    }

    // Después de 3 intentos sin show=true, devolvemos un modelo con show=false
    // La UI mostrará "No disponible" usando la regla de negocio existente
    AppLogger.warning('All 3 attempts failed to get a weather message');
    return const WeatherMessageModel(show: false, value: '');
  }

  // _parseErrorBody() — EXTRAE el mensaje de error del body de la API.
  // WeatherAPI devuelve errores en formato:
  // { "error": { "code": 1006, "message": "No matching location found." } }
  // Este método extrae ese mensaje o devuelve un genérico si no puede parsearlo
  String _parseErrorBody(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final error = json['error'] as Map<String, dynamic>?;
      return error?['message'] as String? ?? 'Unknown error occurred';
    } catch (_) {
      // Si el body no es JSON válido, devolvemos mensaje genérico
      return 'Unknown error occurred';
    }
  }

  // dispose() — CIERRA el cliente HTTP liberando recursos (sockets, conexiones).
  // Importante: siempre llamar dispose() cuando el datasource ya no se necesita
  // para evitar fugas de memoria (memory leaks)
  void dispose() {
    _client.close();
  }
}
