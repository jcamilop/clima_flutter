// weather_repository_impl.dart — IMPLEMENTACIÓN CONCRETA DEL REPOSITORIO (CAPA DE DATOS)
// Esta clase TOMA la interfaz abstracta WeatherRepository (definida en dominio)
// y la IMPLEMENTA usando el datasource remoto (WeatherRemoteDatasource).
// Es el puente entre:
//   - La capa de DOMINIO (que solo conoce la interfaz WeatherRepository)
//   - La capa de DATOS (que sabe de HTTP, JSON, APIs)
// Si en el futuro quisiéramos agregar un datasource local (SQLite), sería AQUÍ
// donde decidiríamos si ir a la red o al caché primero.

// Importa la entidad Weather (dominio) — lo que el repositorio DEBE devolver
import 'package:clima_flutter/features/weather/domain/entities/weather.dart';

// Importa la interfaz abstracta (dominio) — el contrato que implementamos
import 'package:clima_flutter/features/weather/domain/repositories/weather_repository.dart';

// Importa el datasource concreto (datos) — de aquí obtenemos los modelos JSON
import 'package:clima_flutter/features/weather/data/datasources/weather_remote_datasource.dart';

// WeatherRepositoryImpl IMPLEMENTA la interfaz WeatherRepository.
// La palabra clave "implements" obliga a la clase a proporcionar TODOS los métodos
// de la interfaz (en este caso, getWeather()). Si no lo hace, el compilador da error
class WeatherRepositoryImpl implements WeatherRepository {
  // Dependencia concreta del datasource remoto.
  // Aunque es una implementación concreta, el RESTO de la app solo conoce la interfaz
  final WeatherRemoteDatasource remoteDatasource;

  // Constructor que recibe el datasource por inyección de dependencia
  WeatherRepositoryImpl(this.remoteDatasource);

  // getWeather() — IMPLEMENTACIÓN del método definido en WeatherRepository.
  // @override le dice a Dart: "esto reemplaza el método abstracto de la interfaz"
  @override
  Future<Weather> getWeather(String city) async {
    // 1. Llama al datasource remoto → hace HTTP GET a la API
    // 2. Obtiene un WeatherModel (que sabe de JSON)
    // 3. Convierte el Model a Entity con .toEntity()
    //    Así la capa de dominio (y la UI) nunca ven los modelos JSON
    final model = await remoteDatasource.fetchWeather(city);
    return model.toEntity();
  }
}
