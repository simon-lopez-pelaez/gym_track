import '../../domain/entities/clima.dart';

/// Lee la respuesta JSON de Open-Meteo y la convierte en Clima.
class ClimaDto {
  ClimaDto.fromJson(Map<String, dynamic> json)
      : temperatura = (json['current']['temperature_2m'] as num).toDouble(),
        lluvia = (json['current']['precipitation'] as num).toDouble();

  final double temperatura;
  final double lluvia;

  Clima aEntidad() => Clima(temperatura: temperatura, lluvia: lluvia);
}