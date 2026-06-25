// weather_provider.dart — CADENA DE PROVIDERS PARA OBTENER EL CLIMA
// Este archivo define la CADENA COMPLETA de dependencias usando Riverpod:
//   httpClient → remoteDatasource → repository → getWeather → weather(city)
// Cada provider expone una pieza de la arquitectura que el siguiente necesita.
// Usamos @riverpod con code generation (build_runner) para generar el código
// de los providers automáticamente en weather_provider.g.dart

// Importa el Client de http (necesario para el datasource)
import 'package:http/http.dart';

// Importa riverpod_annotation — necesario para la macro @riverpod
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Importa los componentes de cada capa de la arquitectura
import 'package:clima_flutter/features/weather/data/datasources/weather_remote_datasource.dart';
import 'package:clima_flutter/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:clima_flutter/features/weather/domain/entities/weather.dart';
import 'package:clima_flutter/features/weather/domain/entities/weather_message.dart';
import 'package:clima_flutter/features/weather/domain/repositories/weather_repository.dart';
import 'package:clima_flutter/features/weather/domain/usecases/get_weather.dart';

// part 'weather_provider.g.dart' conecta este archivo con el GENERADO por build_runner.
// El archivo .g.dart contiene los providers reales que se crean a partir de las
// funciones anotadas con @riverpod
part 'weather_provider.g.dart';

// Provider del Cliente HTTP — expone un http.Client() único.
// @riverpod genera: httpClientProvider (un Provider<Client>)
// Cualquier parte de la app puede ref.watch(httpClientProvider) para obtener el cliente
@riverpod
Client httpClient(HttpClientRef ref) => Client();

// Provider del Datasource Remoto — necesita el httpClient.
// @riverpod genera: weatherRemoteDatasourceProvider
// Recibe el cliente del provider anterior vía ref.watch()
@riverpod
WeatherRemoteDatasource weatherRemoteDatasource(
  WeatherRemoteDatasourceRef ref,
) {
  return WeatherRemoteDatasource(client: ref.watch(httpClientProvider));
}

// Provider del Repositorio — implementación concreta WeatherRepositoryImpl.
// @riverpod genera: weatherRepositoryProvider
// Toma el datasource recién creado
@riverpod
WeatherRepository weatherRepository(WeatherRepositoryRef ref) {
  return WeatherRepositoryImpl(ref.watch(weatherRemoteDatasourceProvider));
}

// Provider del Caso de Uso — GetWeather (valida + delega al repositorio).
// @riverpod genera: getWeatherProvider
// Recibe el repositorio como dependencia
@riverpod
GetWeather getWeather(GetWeatherRef ref) {
  return GetWeather(ref.watch(weatherRepositoryProvider));
}

// Provider del Clima — FutureProvider.family que trae el clima de UNA ciudad.
// @riverpod genera: weatherProvider (un FutureProvider.autoDispose.family<Weather, String>)
// El parámetro "String city" es el "family" — cada ciudad tiene su propio provider.
// "Future<Weather>" significa que es asíncrono: carga, error o datos.
// Se invoca como: ref.watch(weatherProvider('Medellín'))
@riverpod
Future<Weather> weather(WeatherRef ref, String city) async {
  // Obtiene el caso de uso de la cadena de providers
  final getWeather = ref.watch(getWeatherProvider);

  // Ejecuta el caso de uso: valida ciudad → repositorio → datasource → API → modelo → entidad
  return getWeather(city);
}

// Provider del Mensaje del Clima — FutureProvider independiente.
// @riverpod genera: weatherMessageProvider (un FutureProvider.autoDispose<WeatherMessage>)
// NO depende de la ciudad — la API de mensajes devuelve un mensaje aleatorio genérico.
// Al ser un provider separado, el mensaje se carga en paralelo con el clima principal
// y no bloquea la UI si falla (muestra "No disponible" en vez de un error crítico)
@riverpod
Future<WeatherMessage> weatherMessage(WeatherMessageRef ref) async {
  // Obtiene el datasource directamente (no pasa por repositorio ni use case
  // porque esta API no tiene lógica de negocio adicional)
  final datasource = ref.watch(weatherRemoteDatasourceProvider);

  // Llama al método del datasource: HTTP GET → parseo JSON → modelo
  final model = await datasource.fetchWeatherMessage();

  // Convierte el modelo a entidad de dominio pura
  return model.toEntity();
}
