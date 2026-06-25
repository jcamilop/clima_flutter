// weather_message.dart — ENTIDAD DEL MENSAJE DEL CLIMA (CAPA DE DOMINIO)
// Representa un mensaje textual sobre el clima actual, obtenido de una API externa.
// La API devuelve un objeto "message" con dos campos:
//   - show: booleano que indica si el mensaje debe mostrarse en pantalla
//   - value: el texto del mensaje (ej: "Está bastante nublado hoy")
// Esta entidad es pura de dominio: no sabe de JSON, HTTP ni Flutter.

import 'package:equatable/equatable.dart';

// WeatherMessage — mensaje opcional sobre el clima.
// Si show es false, la UI debe mostrar "No disponible" en vez del value
class WeatherMessage extends Equatable {
  // Indica si el mensaje debe mostrarse (true = mostrar, false = No disponible)
  final bool show;

  // Texto del mensaje (ej: "Está bastante nublado hoy")
  final String value;

  const WeatherMessage({
    required this.show,
    required this.value,
  });

  @override
  List<Object?> get props => [show, value];
}
