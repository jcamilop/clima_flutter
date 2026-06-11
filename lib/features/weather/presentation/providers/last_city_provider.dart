// last_city_provider.dart — PROVIDER DE LA ÚLTIMA CIUDAD VISITADA
// Este provider guarda y recupera la última ciudad que el usuario buscó.
// Usa SharedPreferences para persistencia entre sesiones de la app.
// La primera vez (sin datos guardados) devuelve 'auto:ip' para que WeatherAPI
// detecte la ubicación por dirección IP automáticamente.
// Está implementado como @riverpod con un AsyncNotifier (clase con estado mutable).

// riverpod_annotation para la macro @riverpod y el código generado
import 'package:riverpod_annotation/riverpod_annotation.dart';

// SharedPreferences para persistencia local (disco del dispositivo)
import 'package:shared_preferences/shared_preferences.dart';

// Constantes de la app (storageKeyLastCity, defaultCity)
import 'package:clima_flutter/config/constants/app_constants.dart';

// Conecta con el archivo generado por build_runner (last_city_provider.g.dart)
part 'last_city_provider.g.dart';

// @riverpod en una CLASE (no función) genera un AsyncNotifierProvider.
// La clase debe extender _$LastCity (el nombre generado: _$ + nombre de clase).
// _$LastCity es un AsyncNotifier<String>: estado asíncrono de tipo String (la ciudad)
@riverpod
class LastCity extends _$LastCity {
  // build() — MÉTODO OBLIGATORIO que define el estado INICIAL.
  // Se ejecuta cuando el provider se usa por primera vez.
  // Retorna Future<String> porque SharedPreferences es asíncrono.
  // Si no hay ciudad guardada, retorna 'auto:ip' (detección por IP)
  @override
  Future<String> build() async {
    // Obtiene la instancia de SharedPreferences (lectura del almacén local)
    final prefs = await SharedPreferences.getInstance();

    // Lee el valor guardado con la clave 'last_city'.
    // Si no existe (primera vez), usa 'auto:ip' como valor por defecto
    return prefs.getString(AppConstants.storageKeyLastCity) ??
        AppConstants.defaultCity;
  }

  // setCity() — CAMBIA la ciudad actual y la persiste.
  // Recibe la nueva ciudad (nombre, "lat,lon" o "auto:ip")
  Future<void> setCity(String city) async {
    // Primero pone el estado en "cargando" para que la UI muestre un loading
    // mientras se obtienen los nuevos datos del clima
    state = const AsyncLoading();

    // Luego establece el nuevo valor (la ciudad) como datos disponibles.
    // Esto dispara que los widgets escuchando ref.watch(lastCityProvider) se
    // reconstruyan con la nueva ciudad. Al cambiar la ciudad, el weatherProvider(city)
    // se invalida automáticamente porque el parámetro cambia
    state = AsyncData(city);

    // Persiste el cambio en SharedPreferences para que sobreviva al cierre de la app
    final prefs = await SharedPreferences.getInstance();

    if (city == 'auto:ip') {
      // Si es auto:ip, eliminamos la clave guardada (vuelve a detección por IP)
      await prefs.remove(AppConstants.storageKeyLastCity);
    } else {
      // Si es una ciudad real, la guardamos como string
      await prefs.setString(AppConstants.storageKeyLastCity, city);
    }
  }
}
