// animated_background.dart — FONDO ANIMADO SEGÚN EL CLIMA
// Muestra un gradiente de fondo que CAMBIA según la condición climática
// y si es de día o de noche.
// Condiciones: sunny, cloudy, rainy, snowy, foggy, night (nocturno genérico)
// Sin animación de transición aún (se puede agregar con AnimatedContainer después)

import 'package:flutter/material.dart';

// AnimatedBackground — widget que ocupa toda la pantalla con un gradiente.
// StatelessWidget porque el gradiente se calcula en build() según los parámetros.
// Si quisiéramos transiciones suaves, usaríamos AnimatedContainer en vez de Container
class AnimatedBackground extends StatelessWidget {
  // Condición climática textual ("Sunny", "Cloudy", "Rain", etc.)
  final String condition;
  // Indica si es de día (true = colores cálidos, false = colores nocturnos)
  final bool isDay;

  const AnimatedBackground({
    super.key,
    required this.condition,
    this.isDay = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: _getGradient(),  // El gradiente lo determina _getGradient()
      ),
    );
  }

  // _getGradient() — SELECCIONA el gradiente según condición y día/noche.
  // Convierte la condición a minúsculas para comparación case-insensitive.
  // Cada condición tiene una paleta de 3 colores que evocan ese clima
  LinearGradient _getGradient() {
    // Normaliza a minúsculas para comparar sin importar mayúsculas
    final conditionLower = condition.toLowerCase();

    // NOCTURNO: si es de noche, fondo azul oscuro sin importar el clima
    if (!isDay) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0D1B2A),  // Azul muy oscuro (cielo nocturno profundo)
          Color(0xFF1B2838),  // Azul oscuro medio
          Color(0xFF2C3E50),  // Azul grisáceo
        ],
      );
    }

    // SOLEADO / DESPEJADO: azul cielo → turquesa → naranja (puesta de sol)
    if (conditionLower.contains('sunny') || conditionLower.contains('clear')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF2193B0),  // Azul cielo brillante
          Color(0xFF6DD5ED),  // Turquesa claro
          Color(0xFFFFB75E),  // Naranja cálido
        ],
      );
    }

    // NUBLADO: grises (cielo cubierto)
    if (conditionLower.contains('cloud') || conditionLower.contains('overcast')) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF636363),  // Gris oscuro
          Color(0xFF8E8E8E),  // Gris medio
          Color(0xFFB0B0B0),  // Gris claro
        ],
      );
    }

    // LLUVIOSO: azules apagados y grises (tormenta)
    if (conditionLower.contains('rain') ||
        conditionLower.contains('drizzle') ||
        conditionLower.contains('thunder')) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF2C3E50),  // Gris azulado oscuro
          Color(0xFF4A6070),  // Gris azulado medio
          Color(0xFF6C7B8A),  // Gris claro azulado
        ],
      );
    }

    // NIEVE: tonos azul hielo y blanco (frío)
    if (conditionLower.contains('snow') ||
        conditionLower.contains('blizzard') ||
        conditionLower.contains('ice')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFE0EAF5),  // Azul hielo claro
          Color(0xFFCFD8E6),  // Azul grisáceo claro
          Color(0xFFB0C4DE),  // Azul acero claro
        ],
      );
    }

    // NIEBLA: tonos gris suave (visibilidad reducida)
    if (conditionLower.contains('fog') ||
        conditionLower.contains('mist') ||
        conditionLower.contains('haze')) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF8E9EAB),  // Gris azulado
          Color(0xFFB8C6D0),  // Gris claro
          Color(0xFFD5DEE4),  // Gris muy claro (brumoso)
        ],
      );
    }

    // FALLBACK: si ninguna condición coincide, usa el gradiente soleado
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF2193B0),
        Color(0xFF6DD5ED),
        Color(0xFFFFB75E),
      ],
    );
  }
}
