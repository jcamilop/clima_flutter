// home_screen.dart — PANTALLA PRINCIPAL DE LA APP
// Esta es la pantalla más importante: muestra el clima de la ciudad actual
// con tarjetas de vidrio (glassmorphism), pronóstico por hora y semanal.
// Usa un CustomScrollView con SliverAppBar para scroll suave con efecto de
// "floating" (la barra aparece al hacer scroll hacia arriba).
// Usa Riverpod ConsumerWidget para escuchar cambios en los providers.

import 'package:flutter/material.dart';

// Riverpod ConsumerWidget — permite ref.watch() para escuchar providers
import 'package:flutter_riverpod/flutter_riverpod.dart';

// GoRouter — para navegar a /search y /settings
import 'package:go_router/go_router.dart';

// Extensiones de DateTime — formattedTime para mostrar la última actualización
import 'package:clima_flutter/shared/extensions/datetime_extensions.dart';

// Widget genérico de loading (spinner con mensaje)
import 'package:clima_flutter/shared/widgets/loading_widget.dart';

// Widget genérico de error (icono + mensaje + botón retry)
import 'package:clima_flutter/shared/widgets/error_widget.dart';

// Entidad Weather (dominio) — necesaria para pasar datos a los widgets hijos
import 'package:clima_flutter/features/weather/domain/entities/weather.dart';

// Providers: weatherProvider(city) — FutureProvider.family que trae el clima
import 'package:clima_flutter/features/weather/presentation/providers/weather_provider.dart';

// Providers: lastCityProvider — la ciudad actual (última buscada o auto:ip)
import 'package:clima_flutter/config/constants/app_constants.dart';
import 'package:clima_flutter/features/weather/presentation/providers/last_city_provider.dart';

// Widgets personalizados de clima
import 'package:clima_flutter/features/weather/presentation/widgets/animated_background.dart';
import 'package:clima_flutter/features/weather/presentation/widgets/weather_card.dart';
import 'package:clima_flutter/features/weather/presentation/widgets/hourly_forecast.dart';
import 'package:clima_flutter/features/weather/presentation/widgets/weekly_forecast.dart';

// HomeScreen — PANTALLA PRINCIPAL.
// ConsumerWidget: puede escuchar providers con ref.watch().
// No tiene estado mutable propio — todo el estado viene de los providers
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  // build() recibe WidgetRef ref además de BuildContext.
  // ref es la puerta a todos los providers de Riverpod
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch(lastCityProvider) — se SUSCRIBE al provider de la última ciudad.
    // Cuando el usuario busca una nueva ciudad, lastCityProvider cambia y
    // este widget se RECONSTRUYE automáticamente
    final lastCityAsync = ref.watch(lastCityProvider);

    // valueOrNull: devuelve el valor si el provider tiene datos, null si está
    // cargando o tiene error. Si es null, usamos 'auto:ip' como fallback
    final city = lastCityAsync.valueOrNull ?? AppConstants.defaultCity;

    // weatherProvider(city) — provider FAMILY: cada ciudad tiene su propio
    // FutureProvider. Si city cambia, Riverpod automáticamente cambia al
    // provider de la nueva ciudad
    final weatherAsync = ref.watch(weatherProvider(city));

    // Determina si es de día (la URL del icono contiene "day") — afecta el fondo
    final isDay = weatherAsync.valueOrNull?.iconUrl.contains('day') ?? true;

    // Condición climática para el fondo animado (por defecto "clear")
    final condition = weatherAsync.valueOrNull?.condition ?? 'clear';

    return Scaffold(
      body: Stack(
        children: [
          // CAPA 1 (fondo): gradiente animado que cambia según el clima
          AnimatedBackground(condition: condition, isDay: isDay),

          // CAPA 2 (contenido): SafeArea evita que el contenido choque con
          // el notch / barra de estado del dispositivo
          SafeArea(
            child: RefreshIndicator(
              // onRefresh: cuando el usuario hace PULL-TO-REFRESH,
              // invalida el provider para que se recargue desde la API
              onRefresh: () async {
                ref.invalidate(weatherProvider(city));
              },
              child: CustomScrollView(
                // BouncingScrollPhysics: efecto de rebote al llegar al borde
                // (como en iOS). En Android también se ve bien
                physics: const BouncingScrollPhysics(),

                // Slivers — piezas de scroll que se comportan de forma especial
                slivers: [
                  // SliverAppBar — barra superior con scroll integrado.
                  // floating=true: aparece cuando haces scroll hacia arriba
                  // pinned=false: no se queda fija al hacer scroll hacia abajo
                  SliverAppBar(
                    floating: true,
                    pinned: false,
                    backgroundColor: Colors.transparent,  // Se ve el fondo
                    leading: IconButton(
                      icon: const Icon(Icons.search),
                      // context.push('/search') — navega al buscador
                      onPressed: () => context.push('/search'),
                    ),
                    actions: [
                      IconButton(
                        icon: const Icon(Icons.settings),
                        onPressed: () => context.push('/settings'),
                      ),
                    ],
                  ),

                  // SliverToBoxAdapter — envuelve contenido normal dentro de slivers
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: weatherAsync.when(
                        // when() de AsyncValue maneja los 3 estados posibles:
                        // loading, error, data — sin if/else explícitos

                        // ESTADO LOADING: muestra un spinner con mensaje
                        loading: () => const SizedBox(
                          height: 400,
                          child: LoadingWidget(message: 'Fetching weather...'),
                        ),

                        // ESTADO ERROR: muestra el error + botón retry
                        error: (err, _) => AppErrorWidget(
                          message: err.toString(),
                          onRetry: () => ref.invalidate(weatherProvider(city)),
                        ),

                        // ESTADO DATA: renderiza el contenido del clima
                        data: (weather) => _WeatherContent(weather: weather),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// _WeatherContent — WIDGET PRIVADO que muestra las tarjetas de clima.
// Separado para mantener HomeScreen.build() más limpio y legible.
// Es StatelessWidget porque no tiene estado — todo viene de weather
class _WeatherContent extends StatelessWidget {
  final Weather weather;

  const _WeatherContent({required this.weather});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),

        // Tarjeta principal: ciudad, temperatura, condición, humedad, viento
        WeatherCard(
          cityName: weather.cityName,
          country: weather.country,
          temperature: weather.temperature,
          condition: weather.condition,
          iconUrl: weather.iconUrl,
          humidity: weather.humidity,
          windSpeed: weather.windSpeed,
          // formattedTime es una extensión de DateTime (datetime_extensions.dart)
          lastUpdated: weather.lastUpdated.formattedTime,
        ),

        const SizedBox(height: 16),

        // Pronóstico por hora — solo si hay datos
        if (weather.hourlyForecast.isNotEmpty)
          HourlyForecastWidget(forecasts: weather.hourlyForecast),

        const SizedBox(height: 16),

        // Pronóstico semanal — solo si hay datos
        if (weather.dailyForecast.isNotEmpty)
          WeeklyForecastWidget(forecasts: weather.dailyForecast),

        const SizedBox(height: 32),
      ],
    );
  }
}
