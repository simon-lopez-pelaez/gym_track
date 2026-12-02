import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/entrenador.dart';
import 'view_models/admin_entrenadores_view_model.dart';

/// Crea un entrenador nuevo o edita [entrenador] si se le pasa uno.
/// Usa el mismo ViewModel de la lista, que es quien valida y guarda.
class FormularioEntrenadorPantalla extends StatefulWidget {
  const FormularioEntrenadorPantalla({
    super.key,
    required this.viewModel,
    this.entrenador,
  });

  final AdminEntrenadoresViewModel viewModel;
  final Entrenador? entrenador;

  @override
  State<FormularioEntrenadorPantalla> createState() =>
      _FormularioEntrenadorPantallaState();
}

class _FormularioEntrenadorPantallaState
    extends State<FormularioEntrenadorPantalla> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombre;
  late final TextEditingController _especialidad;
  late final TextEditingController _anios;
  late final TextEditingController _descripcion;
  late final TextEditingController _telefono;
  late final TextEditingController _horario;
  late bool _incluyeRutina;
  late bool _incluyeDieta;
  bool _guardando = false;

  AdminEntrenadoresViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    final e = widget.entrenador;
    _nombre = TextEditingController(text: e?.nombre ?? '');
    _especialidad = TextEditingController(text: e?.especialidad ?? '');
    _anios = TextEditingController(text: e == null ? '' : '${e.anios}');
    _descripcion = TextEditingController(text: e?.descripcion ?? '');
    _telefono = TextEditingController(text: e?.telefono ?? '');
    _horario = TextEditingController(text: e?.horario ?? '');
    _incluyeRutina = e?.incluyeRutina ?? false;
    _incluyeDieta = e?.incluyeDieta ?? false;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _especialidad.dispose();
    _anios.dispose();
    _descripcion.dispose();
    _telefono.dispose();
    _horario.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _guardando = true);
    final error = await _vm.guardar(
      id: widget.entrenador?.id,
      nombre: _nombre.text,
      especialidad: _especialidad.text,
      anios: _anios.text,
      telefono: _telefono.text,
      descripcion: _descripcion.text,
      incluyeRutina: _incluyeRutina,
      incluyeDieta: _incluyeDieta,
      horario: _horario.text,
    );
    if (!mounted) return;
    setState(() => _guardando = false);

    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    messenger.showSnackBar(const SnackBar(content: Text('Entrenador guardado')));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.entrenador != null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(editando ? 'Editar entrenador' : 'Nuevo entrenador'),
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
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: _vm.validarNombre,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _especialidad,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Especialidad',
                  prefixIcon: Icon(Icons.fitness_center),
                ),
                validator: _vm.validarEspecialidad,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _anios,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Años de experiencia',
                  hintText: '5',
                ),
                validator: _vm.validarAnios,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcion,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Incluye rutina personal'),
                      value: _incluyeRutina,
                      onChanged: (v) => setState(() => _incluyeRutina = v),
                    ),
                    SwitchListTile(
                      title: const Text('Incluye dieta personal'),
                      value: _incluyeDieta,
                      onChanged: (v) => setState(() => _incluyeDieta = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telefono,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: const InputDecoration(
                  labelText: 'Teléfono',
                  hintText: '3001234567',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: _vm.validarTelefono,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _horario,
                decoration: const InputDecoration(
                  labelText: 'Horario',
                  hintText: 'lunes a viernes 6 a 9 p. m.',
                  prefixIcon: Icon(Icons.schedule),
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
