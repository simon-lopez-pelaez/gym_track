import 'package:flutter/foundation.dart';

import '../../../domain/entities/usuario.dart';
import '../../../domain/failures/falla.dart';
import '../../../domain/use_cases/guardar_datos_corporales.dart';

class PerfilViewModel extends ChangeNotifier {
  PerfilViewModel(this._guardarDatos, this._usuario);

  final GuardarDatosCorporales _guardarDatos;
  Usuario _usuario;
  bool _cerrado = false;

  bool guardando = false;
  String? error;

  Usuario get usuario => _usuario;

  /// La pantalla lo llama cuando llegan datos nuevos del usuario.
  /// No notifica: la pantalla ya se está reconstruyendo.
  void actualizarUsuario(Usuario nuevo) {
    _usuario = nuevo;
  }

  /// Índice de masa corporal, o null si faltan la altura o el peso.
  double? get imc {
    final altura = _usuario.alturaCm;
    final peso = _usuario.pesoKg;
    if (altura == null || peso == null || altura <= 0) return null;
    final metros = altura / 100;
    return peso / (metros * metros);
  }

  String get imcTexto {
    final valor = imc;
    return valor == null ? '—' : valor.toStringAsFixed(1);
  }

  String get clasificacion {
    final valor = imc;
    if (valor == null) return 'Completa tus datos para calcular tu IMC';
    if (valor < 18.5) return 'Bajo peso';
    if (valor < 25) return 'Peso normal';
    if (valor < 30) return 'Sobrepeso';
    return 'Obesidad';
  }

  String? validarEdad(String? valor) {
    final numero = int.tryParse((valor ?? '').trim());
    if (numero == null) return 'Escribe tu edad';
    if (numero < 10 || numero > 100) return 'Entre 10 y 100';
    return null;
  }

  String? validarAltura(String? valor) {
    final numero = int.tryParse((valor ?? '').trim());
    if (numero == null) return 'Escribe tu altura';
    if (numero < 100 || numero > 250) return 'Entre 100 y 250';
    return null;
  }

  String? validarPeso(String? valor) {
    final numero = double.tryParse((valor ?? '').trim().replaceAll(',', '.'));
    if (numero == null) return 'Escribe tu peso';
    if (numero < 30 || numero > 300) return 'Entre 30 y 300';
    return null;
  }

  /// Devuelve true si se guardó.
  Future<bool> guardar(String edad, String altura, String peso) async {
    final edadNum = int.tryParse(edad.trim());
    final alturaNum = int.tryParse(altura.trim());
    final pesoNum = double.tryParse(peso.trim().replaceAll(',', '.'));
    if (edadNum == null || alturaNum == null || pesoNum == null) return false;

    guardando = true;
    error = null;
    _notificar();
    var guardado = false;
    try {
      await _guardarDatos(
        edad: edadNum,
        alturaCm: alturaNum,
        pesoKg: pesoNum,
      );
      guardado = true;
    } on Falla catch (e) {
      error = e.codigo == 'permission-denied'
          ? 'No tienes permiso para guardar tus datos'
          : 'No se pudieron guardar tus datos';
    }
    guardando = false;
    _notificar();
    return guardado;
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