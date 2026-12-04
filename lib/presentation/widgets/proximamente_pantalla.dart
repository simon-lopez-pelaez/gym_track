import 'package:flutter/material.dart';

class ProximamentePantalla extends StatelessWidget {
  const ProximamentePantalla({
    super.key,
    required this.titulo,
    required this.icono,
  });

  final String titulo;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 64, color: colores.onSurfaceVariant),
            const SizedBox(height: 12),
            const Text('Próximamente'),
          ],
        ),
      ),
    );
  }
}