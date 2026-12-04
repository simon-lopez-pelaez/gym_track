import 'package:flutter/material.dart';

import '../../domain/use_cases/observar_entrenadores.dart';
import '../core/estado_pantalla.dart';
import '../widgets/estados_remotos.dart';
import 'view_models/entrenadores_view_model.dart';

class EntrenadoresPantalla extends StatefulWidget {
  const EntrenadoresPantalla({
    super.key,
    required this.observarEntrenadores,
    this.esPremium = false,
  });

  final ObservarEntrenadores observarEntrenadores;
  final bool esPremium;

  @override
  State<EntrenadoresPantalla> createState() => _EntrenadoresPantallaState();
}

class _EntrenadoresPantallaState extends State<EntrenadoresPantalla> {
  late final EntrenadoresViewModel _viewModel = EntrenadoresViewModel(
    observarEntrenadores: widget.observarEntrenadores,
    esPremium: widget.esPremium,
  );

  @override
  void didUpdateWidget(covariant EntrenadoresPantalla oldWidget) {
    super.didUpdateWidget(oldWidget);
    _viewModel.actualizarPremium(widget.esPremium);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }
}