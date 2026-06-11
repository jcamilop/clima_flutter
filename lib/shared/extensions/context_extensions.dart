// context_extensions.dart — EXTENSIONES DE BuildContext
// Las extensiones de Dart permiten AGREGAR métodos y propiedades a clases EXISTENTES
// sin modificar la clase original ni crear subclases.
// Aquí extendemos BuildContext (el "contexto" de Flutter) para acceder rápidamente
// a propiedades comunes como ancho de pantalla, tema, colores y tipografía.
// Esto elimina la necesidad de escribir MediaQuery.of(context) o Theme.of(context)
// cada vez que necesitamos estos valores.

import 'package:flutter/material.dart';

// "extension ContextExtensions on BuildContext" — Agrega métodos a TODOS los BuildContext.
// En cualquier parte de la app, puedes hacer context.screenWidth o context.colors.primary
extension ContextExtensions on BuildContext {
  // screenWidth — ANCHO de la pantalla en píxeles lógicos
  // MediaQuery.of(this) accede a las métricas de la pantalla actual
  double get screenWidth => MediaQuery.of(this).size.width;

  // screenHeight — ALTO de la pantalla en píxeles lógicos
  double get screenHeight => MediaQuery.of(this).size.height;

  // isSmallScreen — TRUE si la pantalla es pequeña (< 360px de ancho).
  // Útil para adaptar layouts en dispositivos compactos
  bool get isSmallScreen => screenWidth < 360;

  // isLargeScreen — TRUE si la pantalla es grande (> 600px de ancho).
  // Útil para tablets o pantallas anchas donde se puede mostrar más contenido
  bool get isLargeScreen => screenWidth > 600;

  // theme — TEMA COMPLETO de la app (ThemeData con colores, formas, tipografía)
  ThemeData get theme => Theme.of(this);

  // textTheme — SOLO la configuración tipográfica del tema.
  // Acceso rápido a context.textTheme.bodyMedium, headlineSmall, etc.
  TextTheme get textTheme => theme.textTheme;

  // colors — SOLO la paleta de colores del tema (ColorScheme).
  // Acceso rápido a context.colors.primary, context.colors.error, etc.
  ColorScheme get colors => theme.colorScheme;
}
