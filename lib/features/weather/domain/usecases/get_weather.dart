// get_weather.dart — CASO DE USO: OBTENER CLIMA (CAPA DE DOMINIO)
// Un "Caso de Uso" (Use Case) representa UNA operación específica del negocio.
// En Clean Architecture, los use cases orquestan el flujo de datos entre
// la UI (presentación) y el repositorio (datos), agregando lógica de validación.
// Regla: un use case hace UNA SOLA cosa (principio de responsabilidad única).

// Importa la entidad Weather (dominio puro)
import 'package:clima_flutter/features/weather/domain/entities/weather.dart';

// Importa la interfaz del repositorio (abstracción, no implementación concreta)
import 'package:clima_flutter/features/weather/domain/repositories/weather_repository.dart';

// GetWeather es un caso de uso con UNA sola responsabilidad:
// validar la ciudad y delegar al repositorio la obtención del clima.
// El patrón "call()" (método call en Dart) permite usar la clase como función:
// final getWeather = GetWeather(repo); → Weather w = await getWeather('Medellín');
class GetWeather {
  // Dependencia de la abstracción (interfaz), no de la implementación.
  // Esto es el "Dependency Inversion Principle" de SOLID
  final WeatherRepository repository;

  // Constructor que recibe la dependencia por inyección (sin provider, sin new interno)
  GetWeather(this.repository);

  // call() — MÉTODO PRINCIPAL. Al ser "call", podemos invocar:
  // final getWeather = GetWeather(repo); → final w = await getWeather('Medellín');
  // internamente llama a repository.getWeather() con la ciudad ya validada
  Future<Weather> call(String city) async {
    // VALIDACIÓN: el nombre de la ciudad no puede estar vacío
    // trim() elimina espacios al inicio y final: "  Medellín  " → "Medellín"
    if (city.trim().isEmpty) {
      // ArgumentError es una excepción de Dart para parámetros inválidos
      throw ArgumentError('City name cannot be empty');
    }

    // Si pasa la validación, delega al repositorio.
    // El repositorio hará la llamada HTTP, parseará JSON y devolverá un Weather.
    // city.trim() asegura que no enviamos espacios extra a la API
    return repository.getWeather(city.trim());
  }
}
