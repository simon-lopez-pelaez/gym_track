import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/clima.dart';
import '../../../domain/failures/falla.dart';
import '../../../domain/use_cases/obtener_clima.dart';

enum EstadoClima { cargando, listo, error }

class ClimaViewModel extends ChangeNotifier {
  ClimaViewModel(this._obtenerClima) {
    unawaited(cargar());
  }

  final ObtenerClima _obtenerClima;
  bool _cerrado = false;

  EstadoClima estado = EstadoClima.cargando;
  Clima? clima;
  String mensajeError = '';

  bool get llueve => clima?.llueve ?? false;

  String get temperaturaTexto {
    final actual = clima;
    if (actual == null) return '—';
    return '${actual.temperatura.toStringAsFixed(1)} °C';
  }

  String get lluviaTexto {
    final actual = clima;
    if (actual == null) return '';
    return 'Lluvia: ${actual.lluvia.toStringAsFixed(1)} mm';
  }

  String get sugerencia => llueve
      ? 'Hoy llueve: mejor entrena en casa o en el gimnasio'
      : 'Buen clima para entrenar en el parque';

  /// También es el botón "Reintentar": empieza poniendo "cargando".
  Future<void> cargar() async {
    estado = EstadoClima.cargando;
    _notificar();
    try {
      clima = await _obtenerClima();
      estado = EstadoClima.listo;
    } on Falla catch (e) {
      mensajeError = _mensajeDe(e.codigo);
      estado = EstadoClima.error;
    }
    _notificar();
  }

  String _mensajeDe(String codigo) {
    switch (codigo) {
      case 'tiempo-agotado':
        return 'La respuesta tardó demasiado.';
      case 'sin-conexion':
        return 'No hay conexión a internet.';
      default:
        return 'No se pudo consultar el clima.';
    }
  }

  void _notificar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}