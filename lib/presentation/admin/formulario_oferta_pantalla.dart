import 'package:flutter/material.dart';

import '../../domain/entities/oferta.dart';
import 'view_models/admin_ofertas_view_model.dart';

String _texto(num valor) =>
    valor == valor.roundToDouble() ? valor.round().toString() : valor.toString();

class FormularioOfertaPantalla extends StatefulWidget {
  const FormularioOfertaPantalla({
    super.key,
    required this.viewModel,
    this.oferta,
  });

  final AdminOfertasViewModel viewModel;

  final Oferta? oferta;

  @override
  State<FormularioOfertaPantalla> createState() =>
      _FormularioOfertaPantallaState();
}

class _FormularioOfertaPantallaState extends State<FormularioOfertaPantalla> {
  late final _titulo = TextEditingController(text: widget.oferta?.titulo);
  late final _descripcion =
      TextEditingController(text: widget.oferta?.descripcion);
  late final _precio = TextEditingController(
    text: widget.oferta == null ? '' : _texto(widget.oferta!.precioNormal),
  );
  late final _general = TextEditingController(
    text: widget.oferta == null ? '0' : _texto(widget.oferta!.descuentoGeneral),
  );
  late final _premium = TextEditingController(
    text: widget.oferta == null ? '0' : _texto(widget.oferta!.descuentoPremium),
  );
  late final _etiqueta =
      TextEditingController(text: widget.oferta?.etiquetaPromo);
  late final _beneficios = TextEditingController(
    text: widget.oferta?.beneficios.join(', '),
  );

  @override
  void dispose() {
    for (final c in [
      _titulo,
      _descripcion,
      _precio,
      _general,
      _premium,
      _etiqueta,
      _beneficios,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.oferta == null ? 'Nueva oferta' : 'Editar oferta'),
      ),
      body: const Center(
        child: Text('Formulario de oferta'),
      ),
    );
  }
}