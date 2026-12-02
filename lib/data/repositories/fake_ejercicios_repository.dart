import '../../domain/entities/ejercicio.dart';
import '../../domain/entities/grupo_muscular.dart';
import '../../domain/entities/lugar.dart';
import '../../domain/repositories/ejercicios_repository.dart';
import 'fuente_reactiva.dart';

const List<Ejercicio> ejerciciosDeEjemplo = [
  Ejercicio(
    id: 'e1',
    nombre: 'Sentadilla goblet',
    grupo: GrupoMuscular.pierna,
    lugar: Lugar.casa,
    series: 4,
    repeticiones: 12,
    descripcion:
        'Sostén una mancuerna o un peso frente al pecho y baja controlando el movimiento hasta que los muslos queden paralelos al suelo.',
    consejos:
        'Mantén la espalda neutra, apoya todo el pie y evita que las rodillas se vayan hacia adentro.',
  ),
  Ejercicio(
    id: 'e2',
    nombre: 'Peso muerto rumano',
    grupo: GrupoMuscular.pierna,
    lugar: Lugar.casa,
    series: 4,
    repeticiones: 12,
    descripcion:
        'Con el peso frente a los muslos, lleva la cadera hacia atrás con las rodillas ligeramente flexionadas y baja hasta sentir el estiramiento en la parte posterior del muslo.',
    consejos: 'Mantén el peso cerca del cuerpo y la espalda recta todo el tiempo.',
  ),
  Ejercicio(
    id: 'e3',
    nombre: 'Zancadas',
    grupo: GrupoMuscular.pierna,
    lugar: Lugar.casa,
    series: 3,
    repeticiones: 12,
    descripcion: 'Da un paso largo al frente y baja la rodilla trasera hacia el suelo; alterna las piernas.',
    consejos: 'La rodilla delantera no debe pasar la punta del pie.',
  ),
  Ejercicio(
    id: 'e4',
    nombre: 'Puente de glúteo',
    grupo: GrupoMuscular.pierna,
    lugar: Lugar.casa,
    series: 3,
    repeticiones: 15,
    descripcion: 'Acostado boca arriba con las rodillas flexionadas, eleva la cadera apretando los glúteos.',
    consejos: 'Haz una pausa de un segundo arriba.',
  ),
  Ejercicio(
    id: 'e5',
    nombre: 'Prensa de pierna',
    grupo: GrupoMuscular.pierna,
    lugar: Lugar.gimnasio,
    series: 4,
    repeticiones: 12,
    descripcion: 'Empuja la plataforma con ambos pies hasta casi extender las rodillas.',
    consejos: 'No bloquees las rodillas al extender.',
  ),
  Ejercicio(
    id: 'e6',
    nombre: 'Press de pecho',
    grupo: GrupoMuscular.pecho,
    lugar: Lugar.gimnasio,
    series: 4,
    repeticiones: 10,
    descripcion: 'Acostado en el banco, baja la barra al pecho y empújala hacia arriba.',
    consejos: 'Mantén los hombros hacia atrás y los pies firmes en el suelo.',
  ),
  Ejercicio(
    id: 'e7',
    nombre: 'Flexiones',
    grupo: GrupoMuscular.pecho,
    lugar: Lugar.casa,
    series: 4,
    repeticiones: 15,
    descripcion: 'Con las manos a la altura de los hombros, baja el pecho al suelo y empuja.',
    consejos: 'Cuerpo en línea recta, sin dejar caer la cadera.',
  ),
  Ejercicio(
    id: 'e8',
    nombre: 'Jalón al pecho',
    grupo: GrupoMuscular.espalda,
    lugar: Lugar.gimnasio,
    series: 4,
    repeticiones: 10,
    descripcion: 'Tira de la barra hacia la parte alta del pecho llevando los codos hacia abajo.',
    consejos: 'Evita balancear el torso.',
  ),
  Ejercicio(
    id: 'e9',
    nombre: 'Dominadas',
    grupo: GrupoMuscular.espalda,
    lugar: Lugar.parque,
    series: 4,
    repeticiones: 8,
    descripcion: 'Cuélgate de una barra y sube hasta que la barbilla la sobrepase.',
    consejos: 'Baja de forma controlada, sin soltarte.',
  ),
  Ejercicio(
    id: 'e10',
    nombre: 'Curl de bíceps',
    grupo: GrupoMuscular.brazo,
    lugar: Lugar.gimnasio,
    series: 3,
    repeticiones: 12,
    descripcion: 'Flexiona los codos llevando las mancuernas hacia los hombros.',
    consejos: 'Codos pegados al cuerpo.',
  ),
  Ejercicio(
    id: 'e11',
    nombre: 'Press militar',
    grupo: GrupoMuscular.hombro,
    lugar: Lugar.gimnasio,
    series: 4,
    repeticiones: 10,
    descripcion: 'De pie o sentado, empuja las mancuernas por encima de la cabeza.',
    consejos: 'Aprieta el abdomen para no arquear la espalda.',
  ),
  Ejercicio(
    id: 'e12',
    nombre: 'Elevación de piernas',
    grupo: GrupoMuscular.abdomen,
    lugar: Lugar.parque,
    series: 3,
    repeticiones: 15,
    descripcion: 'Colgado o acostado, eleva las piernas rectas hasta formar un ángulo de 90°.',
    consejos: 'Controla la bajada.',
  ),
  Ejercicio(
    id: 'e13',
    nombre: 'Crunch abdominal',
    grupo: GrupoMuscular.abdomen,
    lugar: Lugar.parque,
    series: 3,
    repeticiones: 20,
    descripcion: 'Acostado, eleva los hombros del suelo contrayendo el abdomen.',
    consejos: 'No tires del cuello con las manos.',
  ),
];

class FakeEjerciciosRepository implements EjerciciosRepository {
  FakeEjerciciosRepository({List<Ejercicio> iniciales = ejerciciosDeEjemplo})
      : _fuente = FuenteReactiva<List<Ejercicio>>(List.unmodifiable(iniciales));

  final FuenteReactiva<List<Ejercicio>> _fuente;
  int _contador = 0;

  @override
  Stream<List<Ejercicio>> observar() => _fuente.stream;

  @override
  Future<void> guardar(Ejercicio ejercicio) async {
    final lista = List<Ejercicio>.of(_fuente.valor);
    if (ejercicio.id.isEmpty) {
      lista.add(ejercicio.copyWith(id: 'nuevo_${++_contador}'));
    } else {
      final i = lista.indexWhere((e) => e.id == ejercicio.id);
      if (i >= 0) {
        lista[i] = ejercicio;
      } else {
        lista.add(ejercicio);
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
