import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/entities/oferta.dart';
import '../../../domain/entities/tipo_oferta.dart';
import '../../../domain/use_cases/borrar_oferta.dart';
import '../../../domain/use_cases/guardar_oferta.dart';
import '../../../domain/use_cases/observar_ofertas.dart';
import '../../core/estado_pantalla.dart';

class AdminOfertasViewModel extends ChangeNotifier {
  AdminOfertasViewModel({
    required ObservarOfertas observarOfertas,
    required GuardarOferta guardarOferta,
    required BorrarOferta borrarOferta,
  })  : _observarOfertas = observarOfertas,
        _guardarOferta = guardarOferta,
        _borrarOferta = borrarOferta {
    _suscribir();
  }

  final ObservarOfertas _observarOfertas;
  final GuardarOferta _guardarOferta;
  final BorrarOferta _borrarOferta;

  StreamSubscription<List<Oferta>>? _suscripcion;
  EstadoPantalla _estado = EstadoPantalla.cargando;
  List<Oferta> _ofertas = const [];
  bool _cerrado = false;

  String? errorFormulario;
  bool guardando = false;

  EstadoPantalla get estado => _estado;

  List<Oferta> get ofertas => _ofertas;

  void reintentar() {
    _suscribir();
    notifyListeners();
  }

  void limpiarError() => errorFormulario = null;

  Future<bool> guardar({
    Oferta? original,
    required String titulo,
    required String descripcion,
    required TipoOferta tipo,
    required String precioNormal,
    required String descuentoGeneral,
    required String descuentoPremium,
    required bool gratisPremium,
    required String etiquetaPromo,
    required String beneficios,
    required bool activa,
  }) async {
    final precio = _numero(precioNormal);
    final general = _numero(descuentoGeneral);
    final premium = _numero(descuentoPremium);

    if (titulo.trim().isEmpty) return _rechazar('El título es obligatorio');
    if (precio == null || precio <= 0) {
      return _rechazar('El precio debe ser mayor que 0');
    }
    if (general == null || general < 0 || general > 100) {
      return _rechazar('El descuento general debe estar entre 0 y 100');
    }
    if (premium == null || premium < 0 || premium > 100) {
      return _rechazar('El descuento premium debe estar entre 0 y 100');
    }
    if (premium < general) {
      return _rechazar('El descuento premium no puede ser menor que el general');
    }

    final oferta = Oferta(
      id: original?.id ?? '',
      titulo: titulo.trim(),
      descripcion: descripcion.trim(),
      tipo: tipo,
      precioNormal: precio.round(),
      descuentoGeneral: general.round(),
      descuentoPremium: premium.round(),
      gratisPremium: gratisPremium,
      etiquetaPromo: etiquetaPromo.trim(),
      beneficios: [
        for (final b in beneficios.split(','))
          if (b.trim().isNotEmpty) b.trim(),
      ],
      activa: activa,
    );

    errorFormulario = null;
    guardando = true;
    notifyListeners();
    try {
      await _guardarOferta(oferta);
      return true;
    } catch (_) {
      errorFormulario = 'No se pudo guardar la oferta';
      return false;
    } finally {
      guardando = false;
      if (!_cerrado) notifyListeners();
    }
  }

  Future<bool> borrar(String id) async {
    try {
      await _borrarOferta(id);
      return true;
    } catch (_) {
      return false;
    }
  }

  bool _rechazar(String mensaje) {
    errorFormulario = mensaje;
    notifyListeners();
    return false;
  }

  void _suscribir() {
    _suscripcion?.cancel();
    _estado = EstadoPantalla.cargando;

    _suscripcion = _observarOfertas().listen(
      (lista) {
        _ofertas = lista;
        _estado = lista.isEmpty ? EstadoPantalla.vacio : EstadoPantalla.datos;
        notifyListeners();
      },
      onError: (Object _) {
        _estado = EstadoPantalla.error;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _cerrado = true;
    _suscripcion?.cancel();
    super.dispose();
  }
}

double? _numero(String texto) {
  if (texto.trim().isEmpty) return 0;
  final valor = double.tryParse(texto.trim().replaceAll(',', '.'));
  return valor != null && valor.isFinite ? valor : null;
}