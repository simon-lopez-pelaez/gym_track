import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/ejercicio.dart';
import '../../domain/entities/grupo_muscular.dart';
import '../../domain/entities/lugar.dart';
import 'view_models/admin_ejercicios_view_model.dart';

/// Crea un ejercicio nuevo o edita [ejercicio] si se le pasa uno.
/// Usa el mismo ViewModel de la lista, que es quien valida y guarda.
class FormularioEjercicioPantalla extends StatefulWidget {
  const FormularioEjercicioPantalla({
    super.key,
    required this.viewModel,
    this.ejercicio,
  });

  final AdminEjerciciosViewModel viewModel;
  final Ejercicio? ejercicio;

  @override
  State<FormularioEjercicioPantalla> createState() =>
      _FormularioEjercicioPantallaState();
}

class _FormularioEjercicioPantallaState
    extends State<FormularioEjercicioPantalla> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombre;
  late final TextEditingController _series;
  late final TextEditingController _repeticiones;
  late final TextEditingController _descripcion;
  late final TextEditingController _consejos;
  GrupoMuscular? _grupo;
  Lugar? _lugar;
  bool _guardando = false;

  AdminEjerciciosViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    final e = widget.ejercicio;
    _nombre = TextEditingController(text: e?.nombre ?? '');
    _series = TextEditingController(text: e == null ? '' : '${e.series}');
    _repeticiones =
        TextEditingController(text: e == null ? '' : '${e.repeticiones}');
    _descripcion = TextEditingController(text: e?.descripcion ?? '');
    _consejos = TextEditingController(text: e?.consejos ?? '');
    _grupo = e?.grupo;
    _lugar = e?.lugar;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _series.dispose();
    _repeticiones.dispose();
    _descripcion.dispose();
    _consejos.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _guardando = true);
    final error = await _vm.guardar(
      id: widget.ejercicio?.id,
      nombre: _nombre.text,
      grupo: _grupo,
      lugar: _lugar,
      series: _series.text,
      repeticiones: _repeticiones.text,
      descripcion: _descripcion.text,
      consejos: _consejos.text,
    );
    if (!mounted) return;
    setState(() => _guardando = false);

    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    messenger.showSnackBar(const SnackBar(content: Text('Ejercicio guardado')));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.ejercicio != null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(editando ? 'Editar ejercicio' : 'Nuevo ejercicio'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nombre,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Nombre del ejercicio',
                  prefixIcon: Icon(Icons.fitness_center),
                ),
                validator: _vm.validarNombre,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<GrupoMuscular>(
                initialValue: _grupo,
                decoration: const InputDecoration(
                  labelText: 'Grupo muscular',
                  prefixIcon: Icon(Icons.sports_gymnastics),
                ),
                items: [
                  for (final g in GrupoMuscular.values)
                    DropdownMenuItem(value: g, child: Text(g.etiqueta)),
                ],
                onChanged: (v) => setState(() => _grupo = v),
                validator: _vm.validarGrupo,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Lugar>(
                initialValue: _lugar,
                decoration: const InputDecoration(
                  labelText: 'Lugar',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
                items: [
                  for (final l in Lugar.values)
                    DropdownMenuItem(value: l, child: Text(l.etiqueta)),
                ],
                onChanged: (v) => setState(() => _lugar = v),
                validator: _vm.validarLugar,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _series,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Series',
                  hintText: '4',
                ),
                validator: _vm.validarSeries,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _repeticiones,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Repeticiones',
                  hintText: '12',
                ),
                validator: _vm.validarRepeticiones,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcion,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  hintText: 'Describe la ejecución del ejercicio…',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _consejos,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Consejos (opcional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _guardando ? null : _guardar,
                child: const Text('Guardar'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _guardando ? null : () => Navigator.of(context).maybePop(),
                child: const Text('Cancelar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
