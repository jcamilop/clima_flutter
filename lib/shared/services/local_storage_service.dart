// local_storage_service.dart — SERVICIO DE ALMACENAMIENTO LOCAL
// Encapsula las operaciones de SharedPreferences en métodos tipados y nombrados.
// SharedPreferences es un almacén clave-valor en el dispositivo del usuario.
// Este servicio centraliza el acceso para evitar esparcir claves por todo el código.
// Nota: Actualmente la app usa los providers directamente (lastCityProvider, themeModeProvider)
// en vez de este servicio, pero está disponible para usar cuando sea necesario.

// SharedPreferences — almacenamiento local persistente (clave-valor)
import 'package:shared_preferences/shared_preferences.dart';

// Constantes de la app (nombres de las claves de almacenamiento)
import 'package:clima_flutter/config/constants/app_constants.dart';

// LocalStorageService — wrapper tipado alrededor de SharedPreferences.
// Recibe la instancia de SharedPreferences por inyección de dependencia
class LocalStorageService {
  final SharedPreferences _prefs;  // Instancia de SharedPreferences

  LocalStorageService(this._prefs);

  // getLastCity() — LEE la última ciudad guardada.
  // Si no hay ninguna guardada, devuelve 'auto:ip' (detección por IP)
  String getLastCity() =>
      _prefs.getString(AppConstants.storageKeyLastCity) ??
      AppConstants.defaultCity;

  // setLastCity() — GUARDA la última ciudad visitada
  Future<void> setLastCity(String city) async {
    await _prefs.setString(AppConstants.storageKeyLastCity, city);
  }

  // getThemeMode() — LEE el modo de tema guardado ("light" o "dark")
  String getThemeMode() =>
      _prefs.getString(AppConstants.storageKeyThemeMode) ?? 'light';

  // setThemeMode() — GUARDA la preferencia de tema
  Future<void> setThemeMode(String mode) async {
    await _prefs.setString(AppConstants.storageKeyThemeMode, mode);
  }

  // getTemperatureUnit() — LEE la unidad de temperatura guardada ("celsius" o "fahrenheit")
  String getTemperatureUnit() =>
      _prefs.getString(AppConstants.storageKeyTemperatureUnit) ?? 'celsius';

  // setTemperatureUnit() — GUARDA la preferencia de unidad de temperatura
  Future<void> setTemperatureUnit(String unit) async {
    await _prefs.setString(AppConstants.storageKeyTemperatureUnit, unit);
  }
}
