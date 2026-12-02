import 'dart:async';

/// Valor en memoria que emite su valor actual a cada nuevo oyente y luego
/// cada cambio. Simula el comportamiento de un listener de Firebase.
class FuenteReactiva<T> {
  FuenteReactiva(this._valor);

  T _valor;
  final StreamController<T> _controlador = StreamController<T>.broadcast();

  T get valor => _valor;

  set valor(T nuevo) {
    _valor = nuevo;
    _controlador.add(nuevo);
  }

  Stream<T> get stream => Stream<T>.multi((c) {
        c.add(_valor);
        final sub = _controlador.stream.listen(c.add, onError: c.addError);
        c.onCancel = sub.cancel;
      });
}
