// main.dart — PUNTO DE ENTRADA DE LA APP
// Este es el archivo que Flutter ejecuta primero. Es como el "main()" en C o Java.
// Aquí se inicializa el framework y se monta el árbol de widgets completo.

// Importa el paquete de Material Design de Flutter: proporciona todos los widgets
// visuales (Text, Container, Scaffold, AppBar, etc.) y sigue las guías de Google
import 'package:flutter/material.dart';

// Importa Riverpod: la librería de manejo de estado que usamos en toda la app.
// Riverpod reemplaza a setState() y Provider tradicional con un sistema más
// seguro, tipado y sin necesidad de BuildContext para acceder a datos
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Importa el widget principal ClimaApp desde app.dart
// Separamos main.dart (entry point) de app.dart (widget raíz) para mantener
// cada archivo con una sola responsabilidad
import 'app.dart';

// Función principal — el primer código que se ejecuta al iniciar la app
// Es equivalente al "public static void main(String[] args)" de Java
void main() {
  // Asegura que los bindings del motor de Flutter estén inicializados antes
  // de ejecutar cualquier código que dependa de plugins nativos.
  // Sin esto, llamar a SharedPreferences o a la cámara en initState() crashea
  WidgetsFlutterBinding.ensureInitialized();

  // runApp() es la función que monta el widget raíz en la pantalla.
  // Recibe un widget y lo convierte en el árbol completo de la UI.
  // Todo lo que se renderiza en Flutter nace de aquí
  runApp(
    // ProviderScope es el contenedor raíz de Riverpod.
    // Todos los providers deben vivir dentro de un ProviderScope para funcionar.
    // Es como el "contexto global" donde Riverpod almacena y gestiona el estado.
    // Sin esto, ref.watch(), ref.read() etc. lanzarían errores
    const ProviderScope(
      // ClimaApp es nuestro widget principal (definido en app.dart).
      // Es un ConsumerWidget que usa el themeModeProvider y el appRouterProvider
      child: ClimaApp(),
    ),
  );
}
