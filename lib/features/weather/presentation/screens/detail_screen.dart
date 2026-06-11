// detail_screen.dart — PANTALLA DE DETALLE (PLACEHOLDER)
// Esta pantalla está PENDIENTE de implementar.
// Mostrará información expandida del clima: gráficos de temperatura por hora,
// datos de viento, índice UV, visibilidad, etc.
// Actualmente solo muestra un placeholder.

import 'package:flutter/material.dart';

// DetailScreen — StatelessWidget simple (placeholder).
// StatelessWidget: no tiene estado mutable ni escucha providers.
// Se convertirá a ConsumerWidget cuando implementemos la funcionalidad real
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail')),
      body: const Center(child: Text('Detail Screen')),
    );
  }
}
