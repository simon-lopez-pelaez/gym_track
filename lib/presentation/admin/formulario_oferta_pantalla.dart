import 'package:flutter/material.dart';

import '../../domain/entities/oferta.dart';
import '../../domain/entities/tipo_oferta.dart';
import '../widgets/chips_gym_track.dart';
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

  late TipoOferta _tipo = widget.oferta?.tipo ?? TipoOferta.values.first;
  late bool _gratis = widget.oferta?.gratisPremium ?? false;
  late bool _activa = widget.oferta?.activa ?? true;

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

  Future<void> _guardar() async {
    final ok = await widget.viewModel.guardar(
      original: widget.oferta,
      titulo: _titulo.text,
      descripcion: _descripcion.text,
      tipo: _tipo,
      precioNormal: _precio.text,
      descuentoGeneral: _general.text,
      descuentoPremium: _premium.text,
      gratisPremium: _gratis,
      etiquetaPromo: _etiqueta.text,
      beneficios: _beneficios.text,
      activa: _activa,
    );
    if (!ok || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Oferta guardada')),
    );
    Navigator.of(context).pop();
  }

  Widget _campo(
    TextEditingController controlador,
    String etiqueta, {
    bool numerico = false,
    int lineas = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controlador,
        maxLines: lineas,
        keyboardType: numerico
            ? const TextInputType.numberWithOptions(decimal: true)
            : null,
        decoration: InputDecoration(labelText: etiqueta),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.oferta == null ? 'Nueva oferta' : 'Editar oferta'),
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final error = widget.viewModel.errorFormulario;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _campo(_titulo, 'Título'),
                _campo(_descripcion, 'Descripción', lineas: 3),
                Text('Tipo', style: tema.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tipo in TipoOferta.values)
                      ChipSeleccion(
                        texto: tipo.etiqueta,
                        seleccionado: _tipo == tipo,
                        onSeleccionar: () => setState(() => _tipo = tipo),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _campo(_precio, 'Precio normal (COP)', numerico: true),
                _campo(_general, 'Descuento general (%)', numerico: true),
                _campo(_premium, 'Descuento premium (%)', numerico: true),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Gratis para Premium'),
                  value: _gratis,
                  onChanged: (v) => setState(() => _gratis = v),
                ),
                _campo(_etiqueta, 'Etiqueta promo'),
                _campo(
                  _beneficios,
                  'Beneficios (separados por comas)',
                  lineas: 2,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Activa'),
                  value: _activa,
                  onChanged: (v) => setState(() => _activa = v),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      error,
                      style: TextStyle(color: tema.colorScheme.error),
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: widget.viewModel.guardando ? null : _guardar,
                  child: const Text('Guardar'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}