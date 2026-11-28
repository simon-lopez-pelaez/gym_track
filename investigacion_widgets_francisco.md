Investigación de widgets de Flutter
Programación Móvil
	
Estudiante	Francisco Alexander Peñuela Rodríguez

Grupo	602

Asignatura	Programación Móvil (IF2004)

Programa	Ingeniería Informática

Institución	Institución Universitaria de Envigado (IUE)

---
Widgets investigados

N.º	Widget	Para qué sirve	Dónde lo usaría
1	FilterChip	Marcar o desmarcar opciones pequeñas para filtrar una lista	Filtro de categorías del catálogo

2	RefreshIndicator	Actualizar una lista arrastrándola hacia abajo	Lista de precios del día

3	Badge	Mostrar un número o un punto sobre otro widget	Contador del carrito en la barra superior

Contenido
FilterChip
RefreshIndicator
Badge
Conclusión
Nota sobre los ejemplos
Los ejemplos usan datos inventados de un mercado campesino (productos, categorías y precios), el tipo de aplicación que se desarrolla en clase. Cada ejemplo es un archivo independiente que se pega en DartPad: no importa ni modifica el código del proyecto.
---
1. FilterChip
Qué es y para qué sirve
FilterChip es una pequeña etiqueta con forma de píldora que el usuario marca o desmarca con un toque. Marcada, cambia de color y muestra una palomita; desmarcada, queda como una etiqueta plana con borde. Funciona como un interruptor: cada chip representa un criterio (por ejemplo, una categoría) que está activo o no. Como se pueden marcar varios al mismo tiempo, sirven para combinar filtros.
Resuelve el problema de filtrar una lista con muy pocos toques, sin abrir menús ni pantallas nuevas: todas las opciones están a la vista y el usuario ve al instante cuáles están activas.
Cuándo usarlo y cuándo no
Es buena opción para filtros de un catálogo (categorías, etiquetas, disponibilidad) cuando se puede elegir más de una opción a la vez. No conviene cuando solo puede haber una opción activa (ahí encajan mejor ChoiceChip o SegmentedButton), ni cuando hay decenas de opciones, porque no caben bien en pantalla y es mejor un buscador o una pantalla de filtros.
Dos cosas importantes:
El chip no recuerda si está marcado. El valor de `selected` debe venir de una variable de estado que se actualiza en `onSelected`.
Si `onSelected` es `null`, el chip se ve deshabilitado y no responde al toque.
Ejemplo mínimo
```dart
FilterChip(
  label: const Text('Frutas'),
  selected: marcado,
  onSelected: (valor) {
    setState(() {
      marcado = valor;
    });
  },
)
```
Explicación del ejemplo
`label` es el texto que se ve dentro del chip.
`selected` indica si está marcado en este momento; `marcado` es un `bool` declarado en un StatefulWidget.
`onSelected` se ejecuta al tocar el chip y recibe el nuevo valor (`true` si quedó marcado, `false` si se desmarcó). Ahí se guarda el valor con `setState` para que el chip se redibuje.
Propiedades importantes
Propiedad	Qué hace	Ejemplo
`label`	Widget con el texto del chip (obligatoria).	`label: Text('Frutas')`
`selected`	Si está marcado o no.	`selected: marcado`
`onSelected`	Se ejecuta al tocarlo y recibe un bool. Si es null, el chip queda deshabilitado.	`onSelected: (v) {...}`
`avatar`	Widget pequeño al inicio, como un ícono.	`avatar: Icon(Icons.eco)`
`selectedColor`	Color de fondo cuando está marcado.	`selectedColor: Colors.green[100]`
`checkmarkColor`	Color de la palomita.	`checkmarkColor: Colors.green[900]`
`showCheckmark`	Muestra u oculta la palomita.	`showCheckmark: false`
Ejemplo personalizado
Una pantalla de catálogo con tres filtros de categoría (Frutas, Verduras y Granos). Si no hay ningún filtro marcado se ven todos los productos; si se marcan uno o varios, la lista muestra solo los de esas categorías. Código completo para DartPad:
```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: PantallaFiltros()));

class PantallaFiltros extends StatefulWidget {
  const PantallaFiltros({super.key});

  @override
  State<PantallaFiltros> createState() => _PantallaFiltrosState();
}

class _PantallaFiltrosState extends State<PantallaFiltros> {
  final List<String> _categorias = ['Frutas', 'Verduras', 'Granos'];
  final Set<String> _activas = {};

  final List<Map<String, String>> _productos = [
    {'nombre': 'Lulo', 'categoria': 'Frutas', 'precio': '4.200'},
    {'nombre': 'Fresa', 'categoria': 'Frutas', 'precio': '5.500'},
    {'nombre': 'Maracuyá', 'categoria': 'Frutas', 'precio': '3.800'},
    {'nombre': 'Zanahoria', 'categoria': 'Verduras', 'precio': '1.800'},
    {'nombre': 'Cebolla larga', 'categoria': 'Verduras', 'precio': '2.300'},
    {'nombre': 'Habichuela', 'categoria': 'Verduras', 'precio': '3.000'},
    {'nombre': 'Frijol cargamanto', 'categoria': 'Granos', 'precio': '7.500'},
  ];

  @override
  Widget build(BuildContext context) {
    final visibles = _activas.isEmpty
        ? _productos
        : _productos.where((p) => _activas.contains(p['categoria'])).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo del mercado'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              children: _categorias.map((cat) {
                return FilterChip(
                  label: Text(cat),
                  selected: _activas.contains(cat),
                  selectedColor: Colors.green[100],
                  onSelected: (marcado) {
                    setState(() {
                      if (marcado) {
                        _activas.add(cat);
                      } else {
                        _activas.remove(cat);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView(
              children: visibles.map((p) {
                return ListTile(
                  title: Text(p['nombre']!),
                  subtitle: Text(p['categoria']!),
                  trailing: Text('${p['precio']} COP'),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
```
Las categorías disponibles están en una lista y con `.map(...)` se crea un FilterChip por cada una. Las categorías marcadas se guardan en un `Set` llamado `_activas`, que no admite repetidos y permite agregar y quitar fácilmente. En cada `build` se calcula la lista `visibles`: si el conjunto está vacío se muestra todo, y si no, se filtra con `.where(...)`. El Wrap acomoda los chips en varias líneas si no caben en el ancho de la pantalla.
Experimentos: qué pasa si lo rompo
Si en `onSelected` quito el `setState`, el chip no cambia de color al tocarlo, porque el widget no guarda su estado por sí solo.
Si pongo `onSelected: null`, los chips se ven deshabilitados (grises) y no responden.
Si quito el `Expanded` que envuelve al ListView, la app lanza un error de altura sin límite, porque un ListView dentro de una Column no sabe cuánto espacio ocupar.
Si cambio el `Wrap` por un `Row`, con pantallas angostas los chips se salen del borde en lugar de pasar a la línea siguiente.
Dónde lo usaría en el proyecto del mercado campesino
En la pantalla principal del catálogo, justo encima de la lista de productos. El comprador podría marcar «Frutas» y «Verduras» para ver solo esas categorías y quitar el filtro con otro toque, sin salir de la pantalla. Incluso se podría agregar un chip para «Solo disponibles» y combinarlo con los demás.
Fuentes y ayudas usadas
Documentación oficial: https://api.flutter.dev/flutter/material/FilterChip-class.html
Catálogo de widgets: https://docs.flutter.dev/ui/widgets
Probé los ejemplos en DartPad.
Usé inteligencia artificial (Claude) como apoyo para organizar la investigación y revisar el código.
---
2. RefreshIndicator
Qué es y para qué sirve
RefreshIndicator es un widget que envuelve una lista (o cualquier contenido que se pueda desplazar) y le agrega el gesto de «jalar para actualizar». Cuando el usuario arrastra el contenido hacia abajo estando al inicio, aparece un círculo de progreso arriba; al soltarlo se ejecuta una función que normalmente vuelve a cargar los datos, y el círculo desaparece cuando esa función termina.
Resuelve el problema de dar una forma natural y conocida de refrescar la información sin necesidad de un botón de «Actualizar» ocupando espacio en la pantalla.
Cuándo usarlo y cuándo no
Sirve en pantallas que muestran datos que pueden cambiar con el tiempo: listas de precios, pedidos, noticias, publicaciones. No tiene sentido en pantallas con contenido fijo, ni en pantallas que no se desplazan.
Dos cosas que hay que tener claras:
`onRefresh` debe devolver un `Future`. El indicador se queda girando hasta que ese Future termina; si la función no espera nada, el círculo desaparece al instante y parece que no hizo nada.
El hijo debe ser desplazable (un ListView, por ejemplo). Si la lista es corta y no llena la pantalla, en Android y en escritorio no se puede arrastrar y el indicador nunca aparece, a menos que se agregue `physics: AlwaysScrollableScrollPhysics()` al ListView.
Ejemplo mínimo
```dart
RefreshIndicator(
  onRefresh: () async {
    await Future.delayed(const Duration(seconds: 1));
  },
  child: ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: const [
      ListTile(title: Text('Lulo')),
      ListTile(title: Text('Fresa')),
    ],
  ),
)
```
Explicación del ejemplo
`onRefresh` es una función `async`; con `Future.delayed` se simula una espera de un segundo, como si se estuvieran pidiendo datos a un servidor.
`child` es la lista que se puede arrastrar.
`AlwaysScrollableScrollPhysics` obliga a que la lista siempre se pueda arrastrar, aunque tenga pocos elementos.
Propiedades importantes
Propiedad	Qué hace	Ejemplo
`onRefresh`	Función que devuelve un Future; se ejecuta al soltar (obligatoria).	`onRefresh: _actualizar`
`child`	Contenido desplazable que se envuelve (obligatoria).	`child: ListView(...)`
`color`	Color del círculo de progreso.	`color: Colors.green`
`backgroundColor`	Color del fondo del círculo.	`backgroundColor: Colors.white`
`displacement`	Qué tan abajo se detiene el círculo mientras carga.	`displacement: 60`
`strokeWidth`	Grosor de la línea del círculo.	`strokeWidth: 4`
Ejemplo personalizado
Una pantalla de «Precios del día» con una lista de productos. Al arrastrar hacia abajo se simula una consulta de dos segundos, los precios cambian un poco y arriba se muestra la hora de la última actualización. Código completo para DartPad:
```dart
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

// Permite arrastrar con el mouse en DartPad (por defecto solo funciona con el dedo).
class _ConMouse extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}

void main() => runApp(
      MaterialApp(
        scrollBehavior: _ConMouse(),
        home: const PantallaPrecios(),
      ),
    );

class PantallaPrecios extends StatefulWidget {
  const PantallaPrecios({super.key});

  @override
  State<PantallaPrecios> createState() => _PantallaPreciosState();
}

class _PantallaPreciosState extends State<PantallaPrecios> {
  final Random _azar = Random();
  String _hora = 'Sin actualizar';

  final Map<String, int> _precios = {
    'Lulo': 4200,
    'Fresa': 5500,
    'Zanahoria': 1800,
    'Cebolla larga': 2300,
    'Frijol cargamanto': 7500,
  };

  Future<void> _actualizar() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _precios.updateAll((nombre, precio) {
        final cambio = (_azar.nextInt(5) - 2) * 100;
        return precio + cambio;
      });
      final ahora = DateTime.now();
      _hora = '${ahora.hour}:${ahora.minute.toString().padLeft(2, '0')}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Precios del día'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text('Última actualización: $_hora'),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _actualizar,
              color: Colors.green[700],
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: _precios.entries.map((e) {
                  return ListTile(
                    leading: const Icon(Icons.sell),
                    title: Text(e.key),
                    trailing: Text('${e.value} COP'),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```
Los precios viven en un Map y `_actualizar` es el método que se le pasa a `onRefresh`. Primero espera dos segundos (la «consulta» simulada), y luego cambia cada precio con `updateAll` sumándole una variación aleatoria de entre -200 y +200 pesos. La revisión `if (!mounted) return;` evita llamar `setState` si el usuario salió de la pantalla mientras esperaba. La clase `_ConMouse` solo existe para poder probar el gesto con el mouse en DartPad; en un celular o emulador no hace falta.
Experimentos: qué pasa si lo rompo
Si quito el `await Future.delayed(...)` de `_actualizar`, el círculo desaparece casi de inmediato, porque el Future termina enseguida.
Si quito `physics: AlwaysScrollableScrollPhysics()`, con esta lista corta el gesto deja de funcionar en Android y escritorio, porque la lista no tiene a dónde desplazarse.
Si envuelvo en el RefreshIndicator un `Column` en lugar de un ListView, no pasa nada al arrastrar, porque el hijo no es desplazable.
Si quito `if (!mounted) return;` todo parece funcionar igual, pero se pierde la protección contra el error de usar `setState` en un widget que ya no está en pantalla.
Dónde lo usaría en el proyecto del mercado campesino
En la pantalla de precios del día o en el catálogo de productos. Como los precios del campo cambian seguido, el comprador podría arrastrar la lista para traer los valores más recientes. Si más adelante los productos se consultan a una base de datos, el método que se pasa a `onRefresh` sería el lugar para volver a hacer esa consulta.
Fuentes y ayudas usadas
Documentación oficial: https://api.flutter.dev/flutter/material/RefreshIndicator-class.html
Catálogo de widgets: https://docs.flutter.dev/ui/widgets
Probé los ejemplos en DartPad.
Usé inteligencia artificial (Claude) como apoyo para organizar la investigación y revisar el código.
---
3. Badge
Qué es y para qué sirve
Badge es un widget que coloca una pequeña insignia sobre la esquina de otro widget. La insignia puede llevar un texto o un número (por ejemplo, la cantidad de productos del carrito) o mostrarse solo como un punto de color para indicar que hay algo nuevo. Se usa mucho sobre íconos de la barra superior o de la barra de navegación.
Resuelve el problema de avisar al usuario de un estado o una cantidad sin ocupar espacio extra ni armar a mano un Stack con posiciones.
Cuándo usarlo y cuándo no
Es útil para contadores (carrito, notificaciones, mensajes sin leer) y para marcar elementos nuevos. No es adecuado para mostrar información larga, porque la insignia es pequeña y solo admite textos muy cortos, ni como único medio para comunicar algo importante.
Detalles que conviene saber:
Si no se le da `label`, muestra solo un punto sin texto.
Con `isLabelVisible: false` la insignia se oculta; es la forma de esconderla cuando el contador está en cero.
Es un widget de Material 3 que existe desde Flutter 3.7. Con versiones más viejas aparece el error de que `Badge` no está definido.
No cuenta nada por sí solo: el número viene de una variable de estado.
Ejemplo mínimo
```dart
Badge(
  label: const Text('3'),
  child: const Icon(Icons.shopping_cart),
)
```
Explicación del ejemplo
`child` es el widget sobre el que se coloca la insignia; aquí, un ícono de carrito.
`label` es lo que se ve dentro de la insignia; aquí, el número 3.
La posición (arriba a la derecha) y el color rojo vienen por defecto del tema; no hay que calcular nada.
Propiedades importantes
Propiedad	Qué hace	Ejemplo
`child`	Widget sobre el que se coloca la insignia.	`child: Icon(Icons.mail)`
`label`	Contenido de la insignia. Si no se da, se muestra un punto.	`label: Text('5')`
`isLabelVisible`	Muestra u oculta la insignia.	`isLabelVisible: cantidad > 0`
`backgroundColor`	Color de fondo de la insignia.	`backgroundColor: Colors.orange`
`textColor`	Color del texto.	`textColor: Colors.white`
`alignment`	Esquina donde se ubica respecto al hijo.	`alignment: AlignmentDirectional.topEnd`
`offset`	Desplazamiento fino de la posición.	`offset: Offset(4, -4)`
Además existe el constructor `Badge.count(count: 3, child: ...)`, que recibe directamente un número y arma el texto por ti.
Ejemplo personalizado
Una tienda con una lista de productos y un botón «+» al lado de cada uno. Arriba, en la barra, hay un carrito con una insignia que cuenta cuántos productos se han agregado y que desaparece cuando el carrito está vacío. Un botón de papelera lo vacía. Código completo para DartPad:
```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: PantallaTienda()));

class PantallaTienda extends StatefulWidget {
  const PantallaTienda({super.key});

  @override
  State<PantallaTienda> createState() => _PantallaTiendaState();
}

class _PantallaTiendaState extends State<PantallaTienda> {
  int _cantidad = 0;

  final List<String> _productos = [
    'Lulo',
    'Fresa',
    'Maracuyá',
    'Zanahoria',
    'Habichuela',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tienda del mercado'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              setState(() {
                _cantidad = 0;
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Badge(
              isLabelVisible: _cantidad > 0,
              backgroundColor: Colors.orange[800],
              label: Text('$_cantidad'),
              child: const Icon(Icons.shopping_cart),
            ),
          ),
        ],
      ),
      body: ListView(
        children: _productos.map((nombre) {
          return ListTile(
            title: Text(nombre),
            trailing: IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.green),
              onPressed: () {
                setState(() {
                  _cantidad++;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}
```
La variable `_cantidad` guarda cuántos productos hay en el carrito. Cada botón «+» la aumenta con `setState`, y el Badge la muestra en su `label`. Con `isLabelVisible: _cantidad > 0` la insignia solo aparece cuando hay al menos un producto. El botón de la papelera reinicia el contador a cero, y la insignia desaparece. El `Padding` de la derecha evita que el carrito quede pegado al borde de la pantalla.
Experimentos: qué pasa si lo rompo
Si quito `isLabelVisible`, la insignia se queda mostrando un 0 aunque el carrito esté vacío.
Si quito el `label`, en lugar del número aparece solo un punto pequeño, útil para avisos sin cantidad.
Si en el botón «+» quito el `setState`, el contador interno aumenta pero la insignia no cambia, porque la pantalla no se redibuja.
Si cambio `Colors.orange[800]` por otro color, la insignia cambia de color; si no pongo ninguno, usa el color de error del tema (rojo).
Dónde lo usaría en el proyecto del mercado campesino
En el ícono del carrito de la barra superior de las pantallas principales, para que el comprador vea cuántos productos lleva sin entrar al carrito. También se podría usar un Badge sin número sobre el ícono de pedidos para avisar que hay una actualización del estado de un pedido.
Fuentes y ayudas usadas
Documentación oficial: https://api.flutter.dev/flutter/material/Badge-class.html
Catálogo de widgets: https://docs.flutter.dev/ui/widgets
Probé los ejemplos en DartPad.
Usé inteligencia artificial (Claude) como apoyo para organizar la investigación y revisar el código.
---
Conclusión
Widget	Para qué lo usaría	Lo más importante que aprendí
FilterChip	Filtrar el catálogo por categorías	No recuerda si está marcado: `selected` viene de una variable de estado
RefreshIndicator	Actualizar los precios del día arrastrando	`onRefresh` debe devolver un Future y el hijo debe poder desplazarse
Badge	Mostrar la cantidad de productos del carrito	Se oculta con `isLabelVisible` y el número lo maneja una variable de estado
Los tres widgets resuelven necesidades comunes de una app de compras (filtrar, actualizar y avisar) con muy poco código, y todos encajan en pantallas que necesita el proyecto del mercado campesino.
