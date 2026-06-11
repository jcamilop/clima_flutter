// glass_card.dart — TARJETA CON EFECTO GLASSMORPHISM (VIDRIO ESMERILADO)
// Este widget es REUTILIZABLE: se usa en WeatherCard, HourlyForecastWidget
// y WeeklyForecastWidget. Crea el efecto de "vidrio" moderno que consiste en:
//   1. BackdropFilter con ImageFilter.blur() — desenfoca lo que está detrás
//   2. Fondo semitransparente — deja ver el color de atrás
//   3. Borde semitransparente — simula el borde del vidrio
//   4. Sombra suave — profundidad sutil

// Importa dart:ui como "ui" para acceder a ImageFilter.blur().
// BackdropFilter necesita ui.ImageFilter para el efecto de desenfoque
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

// GlassCard — widget genérico que envuelve cualquier child con efecto glass.
// Acepta padding, margin, height, width como parámetros opcionales
class GlassCard extends StatelessWidget {
  final Widget child;                          // El contenido dentro de la tarjeta
  final EdgeInsetsGeometry? padding;           // Espacio interno (default: 20)
  final EdgeInsetsGeometry? margin;            // Espacio externo
  final double? height;                        // Alto fijo (opcional)
  final double? width;                         // Ancho fijo (opcional)

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    // Detecta si el tema actual es oscuro para ajustar colores y opacidades
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Container exterior: proporciona margen, sombra y bordes redondeados
    return Container(
      height: height,
      width: width,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        // Sombra sutil en 3 capas superpuestas (más natural que una sola sombra fuerte)
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),  // 8% opaco
            blurRadius: 24,          // Muy difuminada
            offset: const Offset(0, 8),  // Desplazada hacia abajo
          ),
        ],
      ),
      // ClipRRect: recorta las esquinas para que el efecto BackdropFilter
      // también tenga bordes redondeados (si no, el desenfoque se sale del borde)
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          // BackdropFilter: aplica un FILTRO a TODO lo que está DETRÁS del widget.
          // En este caso, ImageFilter.blur() desenfoca el fondo con radio 20px
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),

          // Container interno: fondo semitransparente con borde
          child: Container(
            padding: padding ?? const EdgeInsets.all(20),  // Padding por defecto 20
            decoration: BoxDecoration(
              // Fondo semitransparente: blanco al 25% (light) u 8% (dark)
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(24),
              // Borde semitransparente: simula el reflejo del vidrio
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.white.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: child,  // El contenido real de la tarjeta
          ),
        ),
      ),
    );
  }
}
