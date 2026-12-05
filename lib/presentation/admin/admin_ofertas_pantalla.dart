import 'package:flutter/material.dart';

import '../../domain/entities/oferta.dart';
import '../../domain/use_cases/borrar_oferta.dart';
import '../../domain/use_cases/guardar_oferta.dart';
import '../../domain/use_cases/observar_ofertas.dart';
import '../core/estado_pantalla.dart';
import '../widgets/estados_remotos.dart';
import 'formulario_oferta_pantalla.dart';
import 'view_models/admin_ofertas_view_model.dart';

class AdminOfertasPantalla extends StatefulWidget {
  const AdminOfertasPantalla({
    super.key,
    required this.observarOfertas,
    required this.guardarOferta,
    required this.borrarOferta,
  });

  final ObservarOfertas observarOfertas;
  final GuardarOferta guardarOferta;
  final BorrarOferta borrarOferta;

  @override
  State<AdminOfertasPantalla> createState() => _AdminOfertasPantallaState();
}

class _AdminOfertasPantallaState extends State<AdminOfertasPantalla> {
  late final AdminOfertasViewModel _viewModel = AdminOfertasViewModel(
    observarOfertas: widget.observarOfertas,
    guardarOferta: widget.guardarOferta,
    borrarOferta: widget.borrarOferta,
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _abrirFormulario([Oferta? oferta]) {
    _viewModel.limpiarError();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            FormularioOfertaPantalla(viewModel: _viewModel, oferta: oferta),
      ),
    );
  }

  Future<void> _eliminar(Oferta oferta) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar este elemento?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;

    final ok = await _viewModel.borrar(oferta.id);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar la oferta')),
      );
    }
  }

  Widget _contenido() {
    switch (_viewModel.estado) {
      case EstadoPantalla.cargando:
        return const EstadoCargando();
      case EstadoPantalla.error:
        return EstadoError(onReintentar: _viewModel.reintentar);
      case EstadoPantalla.vacio:
        return EstadoVacio(
          icono: Icons.local_offer,
          mensaje: 'Aún no hay ofertas',
          textoAccion: 'Crear oferta',
          onAccion: _abrirFormulario,
        );
      case EstadoPantalla.datos:
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          itemCount: _viewModel.ofertas.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final oferta = _viewModel.ofertas[index];
            return Card(
              child: ListTile(
                leading: Icon(
                  Icons.local_offer,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(oferta.titulo),
                subtitle: Text(
                  '${oferta.tipo.etiqueta} · ${oferta.activa ? 'Activa' : 'Inactiva'}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      tooltip: 'Editar',
                      onPressed: () => _abrirFormulario(oferta),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Eliminar',
                      onPressed: () => _eliminar(oferta),
                    ),
                  ],
                ),
              ),
            );
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ofertas')),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormulario,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => _contenido(),
      ),
    );
  }
}