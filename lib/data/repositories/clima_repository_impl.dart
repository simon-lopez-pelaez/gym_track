import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/clima.dart';
import '../../domain/failures/falla.dart';
import '../../domain/repositories/clima_repository.dart';
import '../dtos/clima_dto.dart';

/// Pide el clima de Envigado a Open-Meteo (servicio gratuito, sin llave).
class ClimaRepositoryImpl implements ClimaRepository {
  ClimaRepositoryImpl(this._cliente);

  final http.Client _cliente;

  static final Uri _url = Uri.parse(
    'https://api.open-meteo.com/v1/forecast'
    '?latitude=6.17&longitude=-75.58'
    '&current=temperature_2m,precipitation,weather_code',
  );

  @override
  Future<Clima> obtener() async {
    try {
      final respuesta =
          await _cliente.get(_url).timeout(const Duration(seconds: 5));
      if (respuesta.statusCode != 200) {
        throw Falla('http-${respuesta.statusCode}');
      }
      return ClimaDto.fromJson(jsonDecode(respuesta.body)).aEntidad();
    } on Falla {
      rethrow;
    } on TimeoutException {
      throw const Falla('tiempo-agotado');
    } on http.ClientException {
      throw const Falla('sin-conexion');
    } catch (_) {
      throw const Falla('respuesta-invalida');
    }
  }
}