// datetime_extensions.dart — EXTENSIONES DE DateTime
// Agrega propiedades de formato de fecha/hora a la clase DateTime de Dart.
// Usa el paquete 'intl' (internacionalización) para formatear fechas.
// En vez de escribir DateFormat('h:mm a').format(date) cada vez,
// puedes escribir date.formattedTime o date.hour12.

// Importa DateFormat del paquete intl — formateador de fechas con patrones locales
import 'package:intl/intl.dart';

// "extension DateTimeExtensions on DateTime" — Agrega getters a TODOS los DateTime.
// Cualquier DateTime en la app ahora tiene .formattedDate, .formattedTime, etc.
extension DateTimeExtensions on DateTime {
  // formattedDate — FECHA COMPLETA: "Monday, Jun 10" (día, mes abreviado, día numérico)
  // Patrón DateFormat: EEEE = día completo, MMM = mes abreviado, d = día del mes
  String get formattedDate => DateFormat('EEEE, MMM d').format(this);

  // formattedTime — HORA: "8:31 PM" (hora:minuto AM/PM)
  // Patrón: h = hora (12h), mm = minutos con cero, a = AM/PM
  String get formattedTime => DateFormat('h:mm a').format(this);

  // formattedDay — DÍA DE LA SEMANA COMPLETO: "Monday", "Tuesday", etc.
  String get formattedDay => DateFormat('EEEE').format(this);

  // formattedShortDay — DÍA ABREVIADO: "Mon", "Tue", "Wed", etc.
  String get formattedShortDay => DateFormat('E').format(this);

  // formattedMonthDay — MES + DÍA: "Jun 10"
  String get formattedMonthDay => DateFormat('MMM d').format(this);

  // hour24 — HORA EN FORMATO 24H: "14", "08", "23" (string de 2 dígitos)
  String get hour24 => DateFormat('HH').format(this);

  // hour12 — HORA EN FORMATO 12H: "2 PM", "8 AM", "11 PM"
  String get hour12 => DateFormat('h a').format(this);
}
