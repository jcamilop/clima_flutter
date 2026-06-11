// weather_repository.dart — INTERFAZ DEL REPOSITORIO DE CLIMA (CAPA DE DOMINIO)
// Define el CONTRATO que cualquier implementación de repositorio debe cumplir.
// En Clean Architecture, las interfaces (abstract class) viven en la capa de dominio,
// mientras que las implementaciones concretas viven en la capa de datos.
// Esto permite cambiar la fuente de datos (API, mock, SQLite) sin tocar el dominio.

// Importa la entidad Weather del dominio (NO importa modelos ni datasources)
import 'package:clima_flutter/features/weather/domain/entities/weather.dart';

// WeatherRepository es una interfaz ABSTRACT — no tiene implementación.
// Cualquier clase que la implemente DEBE proporcionar el método getWeather().
// Ventaja: el use case (GetWeather) depende de esta abstracción, no de la
// implementación concreta. Podemos cambiar HTTP por GraphQL sin modificar el use case
abstract class WeatherRepository {
  // getWeather() — OBTIENE el clima de una ciudad.
  // Parámetro: city (String) — nombre, coordenadas "lat,lon" o "auto:ip"
  // Retorna: Future<Weather> — promesa de que eventualmente tendremos el Weather
  // Puede lanzar: WeatherApiException, SocketException, TimeoutException
  Future<Weather> getWeather(String city);
}
