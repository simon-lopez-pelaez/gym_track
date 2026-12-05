import 'package:flutter/material.dart';

import '../../domain/entities/oferta.dart';
import '../../domain/use_cases/borrar_oferta.dart';
import '../../domain/use_cases/guardar_oferta.dart';
import '../../domain/use_cases/observar_ofertas.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ofertas')),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormulario,
        child: const Icon(Icons.add),
      ),
      body: const Center(
        child: Text('Administración de ofertas'),
      ),
    );
  }
}
