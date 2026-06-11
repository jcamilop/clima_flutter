// logger_service.dart — SERVICIO DE LOGGING (REGISTRO DE EVENTOS)
// Proporciona una interfaz simple para registrar eventos en la consola de depuración
// con diferentes niveles (debug, info, warning, error) y emojis identificativos.
// En modo RELEASE (producción), los mensajes DEBUG se suprimen automáticamente.

// Importa foundation de Flutter para usar debugPrint().
// debugPrint() es como print() pero no se interrumpe con otros logs concurrentes
import 'package:flutter/foundation.dart';

// LogLevel — ENUM con los 4 niveles de logging.
// Define la "gravedad" del mensaje para filtrar en producción
enum LogLevel { debug, info, warning, error }

// AppLogger — clase estática (todos los métodos son static).
// No se instancia — se usa como AppLogger.info('mensaje')
class AppLogger {
  // debug() — MENSAJES DE DEPURACIÓN (se SUPRIMEN en release).
  // Útil para desarrollo: detalles de ejecución, variables temporales, etc.
  static void debug(String message) =>
      _log(LogLevel.debug, message);

  // info() — INFORMACIÓN GENERAL.
  // Eventos normales: "Weather data fetched", "City found: 5 results"
  static void info(String message) =>
      _log(LogLevel.info, message);

  // warning() — ADVERTENCIAS (problemas no críticos).
  // Ej: "Search returned 404" — la app puede continuar pero algo raro pasó.
  // Parámetro opcional error: cualquier objeto adicional para depurar
  static void warning(String message, [Object? error]) =>
      _log(LogLevel.warning, message, error);

  // error() — ERRORES CRÍTICOS (excepciones, fallos de red).
  // Ej: "Network error: SocketException". Falla la operación actual.
  static void error(String message, [Object? error]) =>
      _log(LogLevel.error, message, error);

  // api() — LOG ESPECIALIZADO para peticiones HTTP.
  // Muestra el endpoint y método (GET/POST) en formato "[API] GET /forecast.json"
  static void api(String endpoint, String method) =>
      _log(LogLevel.info, '[API] $method $endpoint');

  // _log() — MÉTODO PRIVADO que formatea e imprime el mensaje.
  // Decide si mostrar o suprimir según el nivel y el modo de compilación
  static void _log(LogLevel level, String message, [Object? error]) {
    // EN MODO RELEASE: los mensajes DEBUG se IGNORAN completamente.
    // kReleaseMode es true cuando la app se compila con "flutter build"
    if (kReleaseMode && level == LogLevel.debug) return;

    // Selecciona un emoji según el nivel (más fácil de identificar visualmente)
    final icon = switch (level) {
      LogLevel.debug => '🔍',    // Lupa — búsqueda/detalle
      LogLevel.info => '📘',     // Libro azul — información
      LogLevel.warning => '⚠️',  // Advertencia
      LogLevel.error => '❌',    // Error
    };

    // Formatea el mensaje: "[NIVEL] [ClimaPro] mensaje"
    final output = '$icon [$level] [ClimaPro] $message';

    // Si hay un objeto de error adicional, lo imprime debajo del mensaje
    if (error != null) {
      debugPrint('$output\n$error');
    } else {
      debugPrint(output);
    }
  }
}
