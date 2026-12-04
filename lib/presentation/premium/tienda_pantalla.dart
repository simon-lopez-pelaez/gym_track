
import 'package:flutter/material.dart';

import '../../domain/entities/oferta.dart';
import '../../domain/use_cases/observar_ofertas.dart';
import '../core/estado_pantalla.dart';
import '../widgets/estados_remotos.dart';
import 'view_models/tienda_view_model.dart';

class TiendaPantalla extends StatefulWidget {
  const TiendaPantalla({
    super.key,
    required this.observarOfertas,
    this.esPremium = false,
  });

  final ObservarOfertas observarOfertas;
  final bool esPremium;

  @override
  State<TiendaPantalla> createState() => _TiendaPantallaState();
}

class _TiendaPantallaState extends State<TiendaPantalla> {
  late final TiendaViewModel _viewModel = TiendaViewModel(
    observarOfertas: widget.observarOfertas,
    esPremium: widget.esPremium,
  );

  @override
  void didUpdateWidget(covariant TiendaPantalla oldWidget) {
    super.didUpdateWidget(oldWidget);
    _viewModel.actualizarPremium(widget.esPremium);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _contenido() {
    switch (_viewModel.estado) {
      case EstadoPantalla.cargando:
        return const EstadoCargando();
      case EstadoPantalla.error:
        return EstadoError(onReintentar: _viewModel.reintentar);
      case EstadoPantalla.vacio:
        return const EstadoVacio(
          icono: Icons.local_offer,
          mensaje: 'No hay ofertas disponibles',
        );
      case EstadoPantalla.datos:
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _viewModel.ofertas.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) => _TarjetaOferta(
            oferta: _viewModel.ofertas[index],
            esPremium: _viewModel.esPremium,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Premium')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => _contenido(),
      ),
    );
  }
}

class _TarjetaOferta extends StatelessWidget {
  const _TarjetaOferta({required this.oferta, required this.esPremium});

  final Oferta oferta;
  final bool esPremium;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(oferta.titulo),
      ),
    );
  }
}
