import 'package:flutter/material.dart';

import '../../domain/entities/usuario.dart';

class InicioPantalla extends StatelessWidget {
  const InicioPantalla({
    super.key,
    required this.usuario,
    required this.entrenadores,
  });

  final Usuario usuario;

  /// Construye la pantalla de entrenadores (la arma main.dart).
  final Widget Function() entrenadores;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final inicial =
        usuario.nombre.isEmpty ? '?' : usuario.nombre[0].toUpperCase();
    return Scaffold(
      appBar: AppBar(title: const Text('Gym Track')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(radius: 24, child: Text(inicial)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Hola, ${usuario.nombre}',
                  style: tema.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text(usuario.rol.etiqueta)),
              Chip(label: Text(usuario.premium ? 'Premium' : 'Normal')),
            ],
          ),
          const SizedBox(height: 16),
          Text('Accesos rápidos', style: tema.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(Icons.calendar_month, color: tema.colorScheme.primary),
              title: const Text('Mi plan semanal'),
              subtitle: const Text('Elige tus días, grupo muscular y lugar'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, '/plan'),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.person, color: tema.colorScheme.primary),
              title: const Text('Entrenadores'),
              subtitle: const Text('Conoce a los entrenadores'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => entrenadores()),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Aquí irán el clima, tu rutina de hoy y las ofertas destacadas.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}