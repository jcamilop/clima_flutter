// search_screen.dart — PANTALLA DE BÚSQUEDA DE CIUDADES
// Permite al usuario buscar ciudades por nombre usando la API de WeatherAPI.
// Implementa:
//   - Debounce de 500ms (no llama a la API en cada letra)
//   - Mínimo 2 caracteres para buscar
//   - Resultados en lista con nombre, país y región
//   - Al seleccionar, guarda la ciudad como "lat,lon" para precisión geográfica
// Usa ConsumerStatefulWidget porque necesita estado mutable (resultados, loading)

import 'dart:async';  // Timer para el debounce

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';  // ConsumerStatefulWidget
import 'package:go_router/go_router.dart';  // context.pop() para volver

// Extensiones de contexto (context.colors, context.textTheme, context.isSmallScreen)
import 'package:clima_flutter/shared/extensions/context_extensions.dart';

// Constantes de la app (searchDebounce)
import 'package:clima_flutter/config/constants/app_constants.dart';

// Provider del datasource (para llamar searchCities())
import 'package:clima_flutter/features/weather/presentation/providers/weather_provider.dart';

// Provider de la última ciudad (para guardar la selección)
import 'package:clima_flutter/features/weather/presentation/providers/last_city_provider.dart';

// SearchScreen — ConsumerStatefulWidget (tiene estado MUTABLE + acceso a providers).
// Necesitamos estado mutable para: _controller, _debounce, _results, _isSearching, _hasSearched.
// ConsumerState<SearchScreen> nos da ref (para providers) Y setState (para estado local)
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

// _SearchScreenState — estado mutable de la búsqueda
class _SearchScreenState extends ConsumerState<SearchScreen> {
  // Controlador del TextField — permite leer/escribir el texto programáticamente
  final _controller = TextEditingController();

  // Timer del debounce — se cancela y recrea en cada cambio de texto
  Timer? _debounce;

  // Lista de resultados de búsqueda (modelo privado _SearchResultItem)
  List<_SearchResultItem> _results = [];

  // Indica si actualmente se está ejecutando una búsqueda (muestra spinner)
  bool _isSearching = false;

  // Indica si el usuario ya ha buscado al menos una vez
  // (diferencia entre "no ha buscado" y "buscó pero no encontró nada")
  bool _hasSearched = false;

  // dispose() — SE EJECUTA cuando el widget se ELIMINA del árbol.
  // Importante: liberar recursos (controlador, timer) para evitar memory leaks
  @override
  void dispose() {
    _controller.dispose();  // Libera el TextEditingController
    _debounce?.cancel();    // Cancela el timer pendiente (si existe)
    super.dispose();        // Siempre llamar al super
  }

  // _onSearchChanged() — SE EJECUTA CADA VEZ que el texto del buscador cambia.
  // Implementa el DEBOUNCE: en lugar de buscar inmediatamente, espera 500ms
  // después de que el usuario DEJE de escribir
  void _onSearchChanged(String query) {
    // Cancela el timer ANTERIOR (si el usuario sigue escribiendo)
    _debounce?.cancel();

    // Si el query tiene menos de 2 caracteres, limpia resultados y no busca
    if (query.trim().length < 2) {
      setState(() {
        _results = [];
        _isSearching = false;
        _hasSearched = false;
      });
      return;
    }

    // Crea un NUEVO timer de 500ms (AppConstants.searchDebounce).
    // Si el usuario no vuelve a escribir en 500ms, se ejecuta _performSearch
    _debounce = Timer(AppConstants.searchDebounce, () {
      _performSearch(query.trim());
    });
  }

  // _performSearch() — EJECUTA LA BÚSQUEDA REAL en la API.
  // Es llamada por el debounce después de 500ms de inactividad
  Future<void> _performSearch(String query) async {
    setState(() => _isSearching = true);

    // ref.read() (NO watch) porque SOLO necesitamos el datasource UNA VEZ
    // para llamar searchCities(). No necesitamos reconstruir si cambia
    final datasource = ref.read(weatherRemoteDatasourceProvider);

    try {
      // Llama a la API de búsqueda de ciudades
      final results = await datasource.searchCities(query);

      setState(() {
        // Mapea los resultados de CitySearchResult a _SearchResultItem
        // Incluye: nombre, ubicación (país + región), y query (lat,lon)
        _results = results
            .map((r) => _SearchResultItem(
                  name: r.name,
                  // location: "Colombia" o "España, Comunidad de Madrid"
                  location:
                      '${r.country}${r.region.isNotEmpty ? ', ${r.region}' : ''}',
                  // query: "6.33,-75.56" — coordenadas para búsqueda precisa
                  query: '${r.lat},${r.lon}',
                ))
            .toList();
        _isSearching = false;
        _hasSearched = true;
      });
    } catch (e) {
      // Si hay error (red), mostramos lista vacía pero marcamos que ya buscó
      setState(() {
        _results = [];
        _isSearching = false;
        _hasSearched = true;
      });
    }
  }

  // _selectCity() — MANEJA LA SELECCIÓN DE UNA CIUDAD DE LA LISTA.
  // Guarda la ciudad en lastCityProvider y vuelve a HomeScreen
  void _selectCity(String city) async {
    // Guarda la ciudad como "lat,lon" en SharedPreferences vía provider.
    // await asegura que se persista antes de navegar de vuelta
    await ref.read(lastCityProvider.notifier).setCity(city);

    // mounted: verifica que el widget SIGA existiendo después del await.
    // Si el usuario cerró la app mientras guardábamos, no intentamos navegar
    if (!mounted) return;

    // context.pop() — vuelve a la pantalla anterior (HomeScreen).
    // Como lastCityProvider cambió, HomeScreen se RECONSTRUIRÁ con la nueva ciudad
    context.pop();
  }

  // build() — CONSTRUYE LA UI de la pantalla de búsqueda
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Barra de búsqueda (TextField)
            _buildSearchBar(context),

            // Resultados o estados vacíos
            Expanded(child: _buildResults(context)),
          ],
        ),
      ),
    );
  }

  // _buildSearchBar() — CONSTRUYE EL CAMPO DE TEXTO DE BÚSQUEDA
  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _controller,     // Controlador para leer/limpiar el texto
        autofocus: true,             // Enfoca automáticamente al abrir la pantalla
        onChanged: _onSearchChanged, // Callback en cada cambio de texto
        decoration: InputDecoration(
          hintText: 'Search city...',               // Texto de ayuda
          prefixIcon: const Icon(Icons.search),      // Icono de lupa al inicio
          // Botón "X" para limpiar — solo visible cuando hay texto
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();     // Limpia el texto
                    _onSearchChanged('');    // Notifica el cambio (limpia resultados)
                  },
                )
              : null,  // Sin botón si no hay texto
        ),
      ),
    );
  }

  // _buildResults() — CONSTRUYE LA LISTA DE RESULTADOS O ESTADOS VACÍOS
  Widget _buildResults(BuildContext context) {
    // Estado LOADING: spinner circular
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    // Estado "BÚSQUEDA SIN RESULTADOS": icono + mensaje
    if (_results.isEmpty && _hasSearched) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64,
                color: context.colors.onSurface.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text('No cities found',
                style: context.textTheme.titleMedium?.copyWith(
                    color: context.colors.onSurface.withValues(alpha: 0.5))),
          ],
        ),
      );
    }

    // Estado "SIN BÚSQUEDA AÚN": icono explorador + mensaje
    if (_results.isEmpty && !_hasSearched) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.travel_explore, size: 64,
                color: context.colors.onSurface.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text('Search for a city',
                style: context.textTheme.titleMedium?.copyWith(
                    color: context.colors.onSurface.withValues(alpha: 0.5))),
          ],
        ),
      );
    }

    // Estado CON RESULTADOS: ListView con separadores
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _results.length,
      separatorBuilder: (_, _) => const Divider(height: 1),  // Línea entre items
      itemBuilder: (context, index) {
        final result = _results[index];
        return ListTile(
          leading: const Icon(Icons.location_city),   // Icono de ciudad
          title: Text(result.name),                    // Nombre de la ciudad
          subtitle: Text(result.location),             // País + región
          trailing: const Icon(Icons.chevron_right),   // Flecha indicando que es tappable
          onTap: () => _selectCity(result.query),      // Al tocar, selecciona la ciudad
        );
      },
    );
  }
}

// _SearchResultItem — MODELO PRIVADO para cada resultado de búsqueda.
// Almacena la info necesaria para mostrar en la lista y seleccionar.
// Es privado (prefijo _) porque solo se usa dentro de este archivo
class _SearchResultItem {
  final String name;       // Nombre de la ciudad (ej: "Bello")
  final String location;   // Ubicación legible (ej: "Colombia, Antioquia")
  final String query;      // Query para la API (ej: "6.33,-75.56")

  const _SearchResultItem({
    required this.name,
    required this.location,
    required this.query,
  });
}
