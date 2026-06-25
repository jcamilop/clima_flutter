// weather_message_model.dart — MODELO DEL MENSAJE DEL CLIMA (CAPA DE DATOS)
// Traduce el JSON de la API de mensajes a un objeto Dart y luego a una entidad de dominio.
// La API devuelve:
// {
//   "apiName": "Weather message api",
//   "description": "Return a random message about the curren weather",
//   "message": {
//     "id": 42462,
//     "show": true,
//     "value": "Está bastante nublado hoy"
//   }
// }
// Solo nos interesa el objeto "message" anidado.

import 'package:clima_flutter/features/weather/domain/entities/weather_message.dart';

// WeatherMessageModel — versión "consciente de JSON" de WeatherMessage.
// Tiene fromJson() para parsear el JSON y toEntity() para convertir a entidad de dominio
class WeatherMessageModel {
  final bool show;    // true = mostrar el mensaje, false = "No disponible"
  final String value;  // Contenido del mensaje textual

  const WeatherMessageModel({
    required this.show,
    required this.value,
  });

  // fromJson() — Parsea el JSON completo de la API y extrae el objeto "message".
  // El JSON tiene esta estructura:
  // { "apiName": "...", "description": "...", "message": { "id": ..., "show": true/false, "value": "..." } }
  // Navegamos json['message'] para llegar al objeto anidado
  factory WeatherMessageModel.fromJson(Map<String, dynamic> json) {
    // Extrae el objeto "message" del JSON raíz
    final message = json['message'] as Map<String, dynamic>? ?? {};

    return WeatherMessageModel(
      // show: booleano que controla la visibilidad. Por defecto false (no mostrar)
      show: message['show'] as bool? ?? false,
      // value: texto del mensaje. Por defecto string vacío
      value: message['value'] as String? ?? '',
    );
  }

  // toEntity() — Convierte el modelo a entidad de dominio pura (WeatherMessage)
  WeatherMessage toEntity() {
    return WeatherMessage(
      show: show,
      value: value,
    );
  }
}
