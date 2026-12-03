import 'package:flutter/material.dart';

import 'registro_pantalla.dart';
import 'view_models/login_view_model.dart';
import 'view_models/registro_view_model.dart';

class LoginPantalla extends StatefulWidget {
  const LoginPantalla({
    super.key,
    required this.viewModel,
    required this.crearRegistro,
  });

  final LoginViewModel viewModel;
  final RegistroViewModel Function() crearRegistro;

  @override
  State<LoginPantalla> createState() => _LoginPantallaState();
}

class _LoginPantallaState extends State<LoginPantalla> {
  final _formulario = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _clave = TextEditingController();

  LoginViewModel get vm => widget.viewModel;

  @override
  void dispose() {
    _correo.dispose();
    _clave.dispose();
    vm.dispose();
    super.dispose();
  }

  void _iniciar() {
    if (!_formulario.currentState!.validate()) return;
    vm.iniciar(_correo.text, _clave.text);
  }

  Future<void> _irARegistro() async {
    final creada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RegistroPantalla(viewModel: widget.crearRegistro()),
      ),
    );
    if (creada == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cuenta creada, inicia sesión')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _cabecera(context),
            Padding(
              padding: const EdgeInsets.all(16),
              child: ListenableBuilder(
                listenable: vm,
                builder: (context, _) => _formularioLogin(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cabecera(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 72, 24, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            tema.colorScheme.primary.withValues(alpha: 0.3),
            tema.scaffoldBackgroundColor,
          ],
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tema.colorScheme.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'GT',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Bienvenido a Gym Track',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Entrena a tu manera',
            style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _formularioLogin(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Form(
      key: _formulario,
      child: Column(
        children: [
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
          if (vm.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(vm.error!, style: TextStyle(color: colores.error)),
            ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: vm.cargando ? null : _iniciar,
              child: vm.cargando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Iniciar sesión'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: vm.cargando ? null : _irARegistro,
            child: const Text('¿No tienes cuenta? Regístrate'),
          ),
        ],
      ),
    );
  }
}