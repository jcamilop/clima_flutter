// app_constants.dart — CONSTANTES GLOBALES DE LA APLICACIÓN
// Centraliza TODOS los valores fijos (URLs, keys, timeouts, nombres de storage)
// para evitar "magic strings" (strings hardcodeadas sin contexto) en el código.
// Si la API key cambia, solo se modifica AQUÍ, no en 10 archivos diferentes.

// Clase con constructor privado: no se puede instanciar (new AppConstants() da error).
// Todas sus propiedades son static, se accede como AppConstants.baseUrl.
// Es un "namespace" al estilo Dart — agrupa constantes relacionadas sin instanciar
class AppConstants {
  // Constructor privado — previene que alguien haga AppConstants()
  AppConstants._();

  // Nombre visible de la app (se podría usar en títulos, meta tags, etc.)
  static const String appName = 'Clima Pro';

  // URL de la API de mensajes del clima (AWS Lambda).
  // Devuelve un mensaje aleatorio sobre el clima actual con un flag show/hide
  static const String weatherMessageUrl =
      'https://7kprjmvqqi3774ml47ulj3ciha0jqdlu.lambda-url.us-east-1.on.aws';

  // URL base de la API de WeatherAPI.com.
  // Todos los endpoints (forecast.json, search.json) se construyen sobre esta base
  static const String baseUrl = 'https://api.weatherapi.com/v1';

  // API Key personal de WeatherAPI.com.
  // Se envía como query parameter ?key=... en cada petición HTTP.
  // Nunca debe subirse a GitHub público — en producción iría en .env o variables de entorno
  static const String apiKey = 'a84aef24f413498790c04051262805';

  // Timeout máximo para peticiones HTTP (15 segundos).
  // Si la API no responde en este tiempo, se lanza TimeoutException y la app
  // muestra un mensaje de "No internet connection"
  static const Duration httpTimeout = Duration(seconds: 15);

  // Tiempo de espera para el debounce del buscador de ciudades (500ms).
  // El debounce evita hacer una llamada API por cada letra que escribe el usuario.
  // Espera 500ms después de que el usuario DEJE de escribir para lanzar la búsqueda
  static const Duration searchDebounce = Duration(milliseconds: 500);

  // Ciudad por defecto que se carga si no hay ninguna guardada en SharedPreferences.
  // 'auto:ip' le dice a WeatherAPI que detecte la ubicación por dirección IP
  static const String defaultCity = 'auto:ip';

  // Claves para guardar/leer datos en SharedPreferences (almacenamiento local clave-valor)
  static const String storageKeyLastCity = 'last_city';           // Última ciudad buscada
  static const String storageKeyThemeMode = 'theme_mode';         // Tema claro/oscuro
  static const String storageKeyTemperatureUnit = 'temp_unit';    // Unidad °C/°F
}
