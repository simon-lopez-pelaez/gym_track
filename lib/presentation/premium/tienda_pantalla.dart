import 'package:flutter/material.dart';

import '../../domain/entities/oferta.dart';
import '../../domain/entities/tipo_oferta.dart';
import '../../domain/use_cases/observar_ofertas.dart';
import '../core/estado_pantalla.dart';
import '../widgets/chips_gym_track.dart';
import '../widgets/estados_remotos.dart';
import 'detalle_oferta_pantalla.dart';
import 'view_models/tienda_view_model.dart';

Color _dorado(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFF5B301)
        : const Color(0xFFB98200);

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
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Cabecera(viewModel: _viewModel),
            Expanded(child: _contenido()),
          ],
        ),
      ),
    );
  }
}

class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.viewModel});

  final TiendaViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final esPremium = viewModel.esPremium;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            color: _dorado(context),
            child: ListTile(
              leading: const Icon(Icons.workspace_premium, color: Colors.black),
              title: Text(
                esPremium ? 'Eres Premium' : 'Hazte Premium',
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                esPremium
                    ? 'Disfruta tus precios exclusivos'
                    : 'Entrenador, dieta y descuentos',
                style: const TextStyle(color: Colors.black87),
              ),
              trailing: esPremium
                  ? null
                  : const Icon(Icons.chevron_right, color: Colors.black),
              onTap: esPremium
                  ? null
                  : () => Navigator.of(context).pushNamed('/hazte-premium'),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pushNamed('/entrenadores'),
            child: const Text('Ver entrenadores'),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChipSeleccion(
                  texto: 'Todos',
                  seleccionado: viewModel.filtro == null,
                  onSeleccionar: () => viewModel.seleccionarFiltro(null),
                ),
                for (final tipo in TipoOferta.values) ...[
                  const SizedBox(width: 8),
                  ChipSeleccion(
                    texto: tipo.etiqueta,
                    seleccionado: viewModel.filtro == tipo,
                    onSeleccionar: () => viewModel.seleccionarFiltro(tipo),
                  ),
                ],
              ],
            ),
          ),
        ],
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
    final esquema = Theme.of(context).colorScheme;
    final descuento =
        TiendaViewModel.descuentoTexto(oferta, esPremium: esPremium);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(Icons.local_offer, color: esquema.primary),
                onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DetalleOfertaPantalla(
              oferta: oferta,
              esPremium: esPremium,
            ),
          ),
        ),
        title: Text(
          oferta.titulo,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (descuento.isNotEmpty)
              Text(
                TiendaViewModel.precioNormalTexto(oferta),
                style: TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: esquema.onSurfaceVariant,
                ),
              ),
            Text(
              TiendaViewModel.precioFinalTexto(oferta, esPremium: esPremium),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: esquema.onSurface,
              ),
            ),
          ],
        ),
        trailing:
            descuento.isEmpty ? null : EtiquetaChip(descuento, destacado: true),
      ),
    );
  }
}