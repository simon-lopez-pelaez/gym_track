import 'package:flutter/material.dart';

import '../../domain/entities/ejercicio.dart';
import '../../domain/use_cases/borrar_ejercicio.dart';
import '../../domain/use_cases/guardar_ejercicio.dart';
import '../../domain/use_cases/observar_ejercicios.dart';
import '../core/estado_pantalla.dart';
import '../widgets/confirmar_borrado.dart';
import '../widgets/estados_remotos.dart';
import 'formulario_ejercicio_pantalla.dart';
import 'view_models/admin_ejercicios_view_model.dart';

class AdminEjerciciosPantalla extends StatefulWidget {
  const AdminEjerciciosPantalla({
    super.key,
    required this.observarEjercicios,
    required this.guardarEjercicio,
    required this.borrarEjercicio,
  });

  final ObservarEjercicios observarEjercicios;
  final GuardarEjercicio guardarEjercicio;
  final BorrarEjercicio borrarEjercicio;

  @override
  State<AdminEjerciciosPantalla> createState() =>
      _AdminEjerciciosPantallaState();
}

class _AdminEjerciciosPantallaState extends State<AdminEjerciciosPantalla> {
  late final AdminEjerciciosViewModel _viewModel = AdminEjerciciosViewModel(
    observarEjercicios: widget.observarEjercicios,
    guardarEjercicio: widget.guardarEjercicio,
    borrarEjercicio: widget.borrarEjercicio,
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _abrirFormulario([Ejercicio? ejercicio]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FormularioEjercicioPantalla(
          viewModel: _viewModel,
          ejercicio: ejercicio,
        ),
      ),
    );
  }

  Future<void> _borrar(Ejercicio ejercicio) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmado = await confirmarBorrado(context);
    if (!confirmado) return;
    final error = await _viewModel.borrar(ejercicio.id);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ejercicios')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Agregar ejercicio',
        onPressed: _abrirFormulario,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          switch (_viewModel.estado) {
            case EstadoPantalla.cargando:
              return const EstadoCargando();
            case EstadoPantalla.error:
              return EstadoError(onReintentar: _viewModel.reintentar);
            case EstadoPantalla.vacio:
              return const EstadoVacio(
                icono: Icons.fitness_center,
                mensaje: 'Aún no hay ejercicios. Toca + para agregar uno.',
              );
            case EstadoPantalla.datos:
              final esquema = Theme.of(context).colorScheme;
              return ListView.separated(
                // Espacio extra abajo para que el botón + no tape el último elemento.
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                itemCount: _viewModel.ejercicios.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final e = _viewModel.ejercicios[i];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.only(left: 16, right: 8),
                      title: Text(
                        e.nombre,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Text('${e.grupo.etiqueta} · ${e.lugar.etiqueta}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Editar',
                            icon: Icon(Icons.edit, color: esquema.secondary),
                            onPressed: () => _abrirFormulario(e),
                          ),
                          IconButton(
                            tooltip: 'Eliminar',
                            icon: Icon(Icons.delete_outline, color: esquema.error),
                            onPressed: () => _borrar(e),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
          }
        },
      ),
    );
  }
}
