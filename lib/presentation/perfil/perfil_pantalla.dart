import 'package:flutter/material.dart';

import '../../domain/entities/usuario.dart';
import '../../domain/use_cases/guardar_datos_corporales.dart';
import 'view_models/perfil_view_model.dart';
import 'view_models/tema_view_model.dart';

class PerfilPantalla extends StatefulWidget {
  const PerfilPantalla({
    super.key,
    required this.usuario,
    required this.alCerrarSesion,
    required this.guardarDatos,
    required this.tema,
  });

  final Usuario usuario;
  final Future<void> Function() alCerrarSesion;
  final GuardarDatosCorporales guardarDatos;
  final TemaViewModel tema;

  @override
  State<PerfilPantalla> createState() => _PerfilPantallaState();
}

class _PerfilPantallaState extends State<PerfilPantalla> {
  final _formulario = GlobalKey<FormState>();
  late final _edad =
      TextEditingController(text: widget.usuario.edad?.toString() ?? '');
  late final _altura =
      TextEditingController(text: widget.usuario.alturaCm?.toString() ?? '');
  late final _peso =
      TextEditingController(text: widget.usuario.pesoKg?.toString() ?? '');
  late final PerfilViewModel _vm =
      PerfilViewModel(widget.guardarDatos, widget.usuario);

  @override
  void didUpdateWidget(covariant PerfilPantalla oldWidget) {
    super.didUpdateWidget(oldWidget);
    _vm.actualizarUsuario(widget.usuario);
  }

  @override
  void dispose() {
    _edad.dispose();
    _altura.dispose();
    _peso.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    final guardado = await _vm.guardar(_edad.text, _altura.text, _peso.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(guardado ? 'Datos guardados' : (_vm.error ?? 'Error')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) => _cuerpo(context),
      ),
    );
  }

  Widget _cuerpo(BuildContext context) {
    final tema = Theme.of(context);
    final usuario = widget.usuario;
    final inicial =
        usuario.nombre.isEmpty ? '?' : usuario.nombre[0].toUpperCase();
    return Form(
      key: _formulario,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(inicial)),
              title: Text(usuario.nombre),
              subtitle: Text(usuario.correo),
            ),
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
          Text('Tus datos', style: tema.textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _edad,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Edad'),
                  validator: _vm.validarEdad,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: _altura,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Altura (cm)'),
                  validator: _vm.validarAltura,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: _peso,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Peso (kg)'),
                  validator: _vm.validarPeso,
                ),
              ),
            ],
          ),
          if (_vm.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _vm.error!,
                style: TextStyle(color: tema.colorScheme.error),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _vm.guardando ? null : _guardar,
            child: _vm.guardando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Guardar datos'),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('IMC', style: tema.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    _vm.imcTexto,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: tema.colorScheme.primary,
                    ),
                  ),
                  Text(_vm.clasificacion),
                  const SizedBox(height: 8),
                  Text(
                    'Es solo una referencia, no un diagnóstico.',
                    style: tema.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: widget.tema,
            builder: (context, _) => Card(
              child: SwitchListTile(
                title: const Text('Tema oscuro'),
                subtitle: const Text('Se recuerda cuando abras la app'),
                value: widget.tema.oscuro,
                onChanged: widget.tema.cambiar,
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: widget.alCerrarSesion,
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}