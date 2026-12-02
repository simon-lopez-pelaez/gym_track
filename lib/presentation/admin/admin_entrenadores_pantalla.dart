import 'package:flutter/material.dart';

import '../../domain/entities/entrenador.dart';
import '../../domain/use_cases/borrar_entrenador.dart';
import '../../domain/use_cases/guardar_entrenador.dart';
import '../../domain/use_cases/observar_entrenadores.dart';
import '../core/estado_pantalla.dart';
import '../widgets/confirmar_borrado.dart';
import '../widgets/estados_remotos.dart';
import 'formulario_entrenador_pantalla.dart';
import 'view_models/admin_entrenadores_view_model.dart';

class AdminEntrenadoresPantalla extends StatefulWidget {
  const AdminEntrenadoresPantalla({
    super.key,
    required this.observarEntrenadores,
    required this.guardarEntrenador,
    required this.borrarEntrenador,
  });

  final ObservarEntrenadores observarEntrenadores;
  final GuardarEntrenador guardarEntrenador;
  final BorrarEntrenador borrarEntrenador;

  @override
  State<AdminEntrenadoresPantalla> createState() =>
      _AdminEntrenadoresPantallaState();
}

class _AdminEntrenadoresPantallaState extends State<AdminEntrenadoresPantalla> {
  late final AdminEntrenadoresViewModel _viewModel = AdminEntrenadoresViewModel(
    observarEntrenadores: widget.observarEntrenadores,
    guardarEntrenador: widget.guardarEntrenador,
    borrarEntrenador: widget.borrarEntrenador,
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _abrirFormulario([Entrenador? entrenador]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FormularioEntrenadorPantalla(
          viewModel: _viewModel,
          entrenador: entrenador,
        ),
      ),
    );
  }

  Future<void> _borrar(Entrenador entrenador) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmado = await confirmarBorrado(context);
    if (!confirmado) return;
    final error = await _viewModel.borrar(entrenador.id);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entrenadores')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Agregar entrenador',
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
                icono: Icons.person,
                mensaje: 'Aún no hay entrenadores. Toca + para agregar uno.',
              );
            case EstadoPantalla.datos:
              final esquema = Theme.of(context).colorScheme;
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                itemCount: _viewModel.entrenadores.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final e = _viewModel.entrenadores[i];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.only(left: 16, right: 8),
                      leading: CircleAvatar(
                        backgroundColor: esquema.primary,
                        foregroundColor: Colors.white,
                        child: Text(
                          e.nombre.isEmpty ? '?' : e.nombre[0].toUpperCase(),
                        ),
                      ),
                      title: Text(
                        e.nombre,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Text('${e.especialidad} · ${e.anios} años'),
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
