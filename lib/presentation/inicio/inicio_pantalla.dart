import 'package:flutter/material.dart';

import '../../domain/entities/usuario.dart';
import '../../domain/use_cases/obtener_clima.dart';
import 'view_models/clima_view_model.dart';

class InicioPantalla extends StatefulWidget {
  const InicioPantalla({
    super.key,
    required this.usuario,
    required this.entrenadores,
    required this.obtenerClima,
  });

  final Usuario usuario;

  /// Construye la pantalla de entrenadores (la arma main.dart).
  final Widget Function() entrenadores;

  final ObtenerClima obtenerClima;

  @override
  State<InicioPantalla> createState() => _InicioPantallaState();
}

class _InicioPantallaState extends State<InicioPantalla> {
  late final ClimaViewModel _clima = ClimaViewModel(widget.obtenerClima);

  @override
  void dispose() {
    _clima.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final usuario = widget.usuario;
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
          ListenableBuilder(
            listenable: _clima,
            builder: (context, _) => _tarjetaClima(context),
          ),
          const SizedBox(height: 16),
          Text('Accesos rápidos', style: tema.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading:
                  Icon(Icons.calendar_month, color: tema.colorScheme.primary),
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
                MaterialPageRoute(builder: (_) => widget.entrenadores()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaClima(BuildContext context) {
    final tema = Theme.of(context);

    if (_clima.estado == EstadoClima.cargando) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 16),
              Expanded(child: Text('Consultando el clima de Envigado…')),
            ],
          ),
        ),
      );
    }

    if (_clima.estado == EstadoClima.error) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.cloud_off, color: tema.colorScheme.error),
              const SizedBox(width: 16),
              Expanded(child: Text(_clima.mensajeError)),
              TextButton(
                onPressed: _clima.cargar,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              _clima.llueve ? Icons.water_drop : Icons.wb_sunny,
              size: 36,
              color: tema.colorScheme.primary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Envigado · ${_clima.temperaturaTexto}',
                    style: tema.textTheme.titleMedium,
                  ),
                  Text(_clima.lluviaTexto, style: tema.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(_clima.sugerencia),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}