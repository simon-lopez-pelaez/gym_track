import '../../domain/entities/entrenador.dart';
import '../../domain/repositories/entrenadores_repository.dart';
import 'fuente_reactiva.dart';

const List<Entrenador> entrenadoresDeEjemplo = [
  Entrenador(
    id: 't1',
    nombre: 'Carlos Mejía',
    especialidad: 'Hipertrofia',
    anios: 6,
    telefono: '3001234567',
    descripcion: 'Planes de fuerza y volumen para todos los niveles.',
    incluyeRutina: true,
    incluyeDieta: true,
    horario: 'lunes a viernes 6 a 9 p. m.',
  ),
  Entrenador(
    id: 't2',
    nombre: 'Laura Gómez',
    especialidad: 'Entrenamiento funcional',
    anios: 4,
    telefono: '3109876543',
    descripcion: 'Rutinas funcionales para casa y parque.',
    incluyeRutina: true,
    horario: 'martes y jueves 5 a 8 p. m.',
  ),
  Entrenador(
    id: 't3',
    nombre: 'Andrés Ruiz',
    especialidad: 'Pérdida de peso',
    anios: 8,
    telefono: '3205551234',
    descripcion: 'Acompañamiento en cardio y alimentación.',
    incluyeDieta: true,
    horario: 'lunes a sábado 6 a 8 a. m.',
  ),
];

class FakeEntrenadoresRepository implements EntrenadoresRepository {
  FakeEntrenadoresRepository({List<Entrenador> iniciales = entrenadoresDeEjemplo})
      : _fuente = FuenteReactiva<List<Entrenador>>(List.unmodifiable(iniciales));

  final FuenteReactiva<List<Entrenador>> _fuente;
  int _contador = 0;

  @override
  Stream<List<Entrenador>> observar() => _fuente.stream;

  @override
  Future<void> guardar(Entrenador entrenador) async {
    final lista = List<Entrenador>.of(_fuente.valor);
    if (entrenador.id.isEmpty) {
      lista.add(entrenador.copyWith(id: 'nuevo_${++_contador}'));
    } else {
      final i = lista.indexWhere((e) => e.id == entrenador.id);
      if (i >= 0) {
        lista[i] = entrenador;
      } else {
        lista.add(entrenador);
      }
    }
    _fuente.valor = List.unmodifiable(lista);
  }

  @override
  Future<void> borrar(String id) async {
    _fuente.valor =
        List.unmodifiable(_fuente.valor.where((e) => e.id != id).toList());
  }
}
