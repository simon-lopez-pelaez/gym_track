import 'package:flutter/material.dart';

/// Capa de confirmación construida con showDialog + Dialog (sin AlertDialog).
/// Devuelve true solo si la persona confirma.
Future<bool> confirmarBorrado(
  BuildContext context, {
  String mensaje = '¿Eliminar este elemento?',
}) async {
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (contextoDialogo) => Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(mensaje, style: Theme.of(contextoDialogo).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Esta acción no se puede deshacer.',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(contextoDialogo).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(contextoDialogo).pop(false),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(contextoDialogo).colorScheme.error,
                    ),
                    onPressed: () => Navigator.of(contextoDialogo).pop(true),
                    child: const Text('Eliminar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return confirmado ?? false;
}
