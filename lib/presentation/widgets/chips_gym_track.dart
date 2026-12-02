import 'package:flutter/material.dart';

/// Chip informativo (no interactivo). [destacado] lo pinta con el color primario.
class EtiquetaChip extends StatelessWidget {
  const EtiquetaChip(this.texto, {super.key, this.destacado = false});

  final String texto;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Chip(
      label: Text(
        texto,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: destacado ? Colors.white : esquema.onSurfaceVariant,
        ),
      ),
      backgroundColor: destacado ? esquema.primary : esquema.surfaceContainerHighest,
      side: BorderSide.none,
      shape: const StadiumBorder(),
    );
  }
}

/// Chip seleccionable (grupo muscular, lugar).
class ChipSeleccion extends StatelessWidget {
  const ChipSeleccion({
    super.key,
    required this.texto,
    required this.seleccionado,
    required this.onSeleccionar,
  });

  final String texto;
  final bool seleccionado;
  final VoidCallback onSeleccionar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(
        texto,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: seleccionado ? Colors.white : esquema.onSurfaceVariant,
        ),
      ),
      selected: seleccionado,
      showCheckmark: false,
      selectedColor: esquema.primary,
      backgroundColor: esquema.surfaceContainerHighest,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      onSelected: (_) => onSeleccionar(),
    );
  }
}
