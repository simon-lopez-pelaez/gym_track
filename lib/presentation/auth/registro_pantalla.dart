import 'package:flutter/material.dart';

import 'view_models/registro_view_model.dart';

class RegistroPantalla extends StatefulWidget {
  const RegistroPantalla({super.key, required this.viewModel});

  final RegistroViewModel viewModel;

  @override
  State<RegistroPantalla> createState() => _RegistroPantallaState();
}

class _RegistroPantallaState extends State<RegistroPantalla> {
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  final _confirmar = TextEditingController();

  RegistroViewModel get vm => widget.viewModel;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _clave.dispose();
    _confirmar.dispose();
    vm.dispose();
    super.dispose();
  }

  Future<void> _crear() async {
    if (!_formulario.currentState!.validate()) return;
    final creada = await vm.registrar(_nombre.text, _correo.text, _clave.text);
    if (creada && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) => _cuerpo(context),
      ),
    );
  }

  Widget _cuerpo(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Form(
      key: _formulario,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _nombre,
            decoration: const InputDecoration(
              labelText: 'Nombre',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: vm.validarNombre,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _correo,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Correo electrónico',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: vm.validarCorreo,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _clave,
            obscureText: !vm.verClave,
            decoration: InputDecoration(
              labelText: 'Contraseña',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  vm.verClave ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: vm.alternarClave,
              ),
            ),
            validator: vm.validarClave,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _confirmar,
            obscureText: !vm.verClave,
            decoration: const InputDecoration(
              labelText: 'Confirmar contraseña',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            validator: (valor) => vm.validarConfirmacion(valor, _clave.text),
          ),
          if (vm.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(vm.error!, style: TextStyle(color: colores.error)),
            ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: vm.cargando ? null : _crear,
              child: vm.cargando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Crear cuenta'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: vm.cargando ? null : () => Navigator.pop(context),
            child: const Text('Ya tengo cuenta'),
          ),
        ],
      ),
    );
  }
}