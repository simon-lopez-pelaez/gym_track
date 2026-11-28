Investigación de widgets de Flutter
Programación Móvil
	
Estudiante	Simón López Peláez

Grupo	602

Asignatura	Programación Móvil (IF2004)

Programa	Ingeniería Informática

Institución	Institución Universitaria de Envigado (IUE)

Fecha	28 de noviembre de 2026
---
Widgets investigados

N.º	Widget	Para qué sirve	Dónde lo usaría
1	ExpansionTile	Fila de lista que se despliega para mostrar el detalle	Lista de productos

2	Dismissible	Quitar un elemento deslizándolo con el dedo	Carrito de compras

3	SegmentedButton	Elegir una opción entre pocas, en una barra de botones	Unidad de venta de un producto

Contenido
ExpansionTile
Dismissible
SegmentedButton
Conclusión
Nota sobre los ejemplos
Los ejemplos usan datos inventados de un mercado campesino (productos, precios y fincas), el mismo tipo de aplicación que estamos desarrollando en clase. Cada ejemplo es un archivo independiente que se pega en DartPad: no importa ni modifica el código del proyecto.
---
1. ExpansionTile
Qué es y para qué sirve
ExpansionTile es una fila de lista que se puede desplegar. Al principio muestra solo una línea con título (y opcionalmente subtítulo e íconos); cuando el usuario la toca, se abre hacia abajo y deja ver una lista de widgets hijos. Al tocarla otra vez, se vuelve a plegar. El ícono de flecha de la derecha gira solo para indicar si está abierta o cerrada.
Resuelve el problema de mostrar información en capas: lo básico siempre visible y el detalle disponible solo si el usuario lo pide. Así la pantalla no se llena de datos y no hace falta crear una pantalla aparte para cada elemento.
Cuándo usarlo y cuándo no
Es buena opción en listas donde cada elemento tiene datos secundarios: detalles de un producto, preguntas frecuentes, secciones de una configuración. No conviene si el usuario casi siempre necesita ver el detalle, porque lo obligaría a tocar cada fila para nada, ni si el contenido desplegado es enorme, porque ahí es mejor navegar a otra pantalla.
Un detalle útil: ExpansionTile maneja su estado de abierto/cerrado por sí mismo. No hace falta un StatefulWidget solo para que se abra y se cierre; solo se necesita uno si queremos reaccionar a ese cambio o controlarlo desde afuera.
Ejemplo mínimo
```dart
ExpansionTile(
  title: const Text('Tomate chonto'),
  children: const [
    ListTile(title: Text('Precio: \$2.500 por libra')),
    ListTile(title: Text('Vendedor: Finca La Esperanza')),
  ],
)
```
Explicación del ejemplo
`title` es lo que siempre se ve.
`children` son los widgets que aparecen al desplegar; aquí son dos ListTile con el precio y el vendedor.
Se escribe `\$` porque en Dart el símbolo `$` se usa para interpolar variables, así que para mostrarlo como texto hay que escaparlo.
Propiedades importantes
Propiedad	Qué hace	Ejemplo
`title`	Widget que se muestra siempre (obligatoria).	`title: Text('Tomate chonto')`
`children`	Widgets que aparecen al desplegar.	`children: [Text('Detalle')]`
`subtitle`	Texto pequeño debajo del título.	`subtitle: Text('2.500 por libra')`
`leading`	Widget al inicio de la fila, como un ícono.	`leading: Icon(Icons.eco)`
`initiallyExpanded`	Si arranca abierto.	`initiallyExpanded: true`
`onExpansionChanged`	Se ejecuta al abrir o cerrar y recibe un bool.	`onExpansionChanged: (abierto) {...}`
`childrenPadding`	Espacio alrededor del contenido desplegado.	`childrenPadding: EdgeInsets.all(16)`
`iconColor`	Color de la flecha cuando está abierto.	`iconColor: Colors.green`
Ejemplo personalizado
Una lista de productos de un mercado campesino. Cada producto muestra su nombre y precio, y al abrirlo aparece la finca y el municipio de origen. Arriba hay un texto que se actualiza con el último producto que el usuario abrió o cerró. Código completo para DartPad:
```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: PantallaProductos()));

class PantallaProductos extends StatefulWidget {
  const PantallaProductos({super.key});

  @override
  State<PantallaProductos> createState() => _PantallaProductosState();
}

class _PantallaProductosState extends State<PantallaProductos> {
  String _ultimo = 'Ningún producto abierto todavía';

  final List<Map<String, String>> _productos = [
    {'nombre': 'Tomate chonto', 'precio': '2.500', 'finca': 'La Esperanza', 'origen': 'San Vicente'},
    {'nombre': 'Papa criolla', 'precio': '3.200', 'finca': 'El Mirador', 'origen': 'Santa Rosa de Osos'},
    {'nombre': 'Mora de Castilla', 'precio': '4.800', 'finca': 'Alto Verde', 'origen': 'Guarne'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos del mercado'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              _ultimo,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView(
              children: _productos.map((p) {
                return ExpansionTile(
                  leading: const Icon(Icons.eco, color: Colors.green),
                  title: Text(p['nombre']!),
                  subtitle: Text('\$${p['precio']} por libra'),
                  iconColor: Colors.green[700],
                  childrenPadding: const EdgeInsets.fromLTRB(72, 0, 16, 12),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  onExpansionChanged: (abierto) {
                    setState(() {
                      _ultimo = abierto
                          ? 'Viendo el detalle de ${p['nombre']}'
                          : 'Detalle cerrado: ${p['nombre']}';
                    });
                  },
                  children: [
                    Text('Finca: ${p['finca']}'),
                    Text('Origen: ${p['origen']}'),
                  ],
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
Los productos están en una lista de mapas y con `.map(...)` se genera un ExpansionTile por cada uno. `onExpansionChanged` recibe `true` si el usuario acaba de abrir la fila y `false` si la cerró, y con eso se cambia el texto de arriba. El `childrenPadding` con 72 a la izquierda hace que el detalle quede alineado con el título y no pegado al ícono.
Lo que hay que probar al romperlo: si quito el `Expanded` que envuelve al ListView, la app lanza un error de altura infinita, porque un ListView dentro de una Column no sabe cuánto espacio ocupar. Si dejo `onExpansionChanged` sin actualizar el estado, el texto de arriba no cambia, aunque la fila sí se abra, porque el ExpansionTile se abre solo.
Dónde lo usaría en el proyecto del mercado campesino
En la pantalla donde se listan los productos. Cada producto se vería como una fila compacta con nombre y precio, y al desplegarla mostraría quién lo vende, de dónde viene y su disponibilidad. Así el usuario recorre el catálogo rápido sin entrar a una pantalla nueva por cada producto.
Fuentes y ayudas usadas
Documentación oficial: https://api.flutter.dev/flutter/material/ExpansionTile-class.html
Catálogo de widgets: https://docs.flutter.dev/ui/widgets
Probé los ejemplos en DartPad.
Usé inteligencia artificial (Claude) como apoyo para organizar la investigación y revisar el borrador del código.
---
2. Dismissible
Qué es y para qué sirve
Dismissible es un widget que envuelve a otro y le permite al usuario descartarlo deslizándolo con el dedo hacia un lado. Mientras se desliza, detrás del elemento aparece un fondo (por ejemplo, rojo con un ícono de basura); si el usuario lo suelta lo suficientemente lejos, el elemento sale de la pantalla y se avisa con una función.
Resuelve el problema de ofrecer el gesto de "deslizar para eliminar" que ya conocen los usuarios de correo y mensajería, sin programar el arrastre, la animación ni el cálculo de la distancia a mano.
Cuándo usarlo y cuándo no
Es ideal en listas donde eliminar o archivar un elemento es una acción frecuente y de bajo riesgo: un carrito de compras, una lista de tareas, notificaciones. No es adecuado para acciones peligrosas o difíciles de revertir sin confirmación, ni en listas donde el deslizamiento horizontal ya se use para otra cosa (como un carrusel).
Dos reglas que hay que cumplir o Flutter lanza error:
Cada Dismissible necesita una `key` única y estable (por ejemplo `ValueKey(item)`), para que Flutter sepa cuál elemento se está descartando.
En `onDismissed` hay que quitar el elemento de la lista de datos. Si solo se desliza y no se elimina de la lista, el widget sigue "vivo" en el árbol y aparece el error de que un Dismissible descartado todavía hace parte del árbol.
Ejemplo mínimo
```dart
Dismissible(
  key: const ValueKey('cilantro'),
  onDismissed: (direccion) {
    debugPrint('Elemento descartado');
  },
  child: const ListTile(title: Text('Cilantro')),
)
```
Explicación del ejemplo
El ListTile es el contenido que se puede deslizar y la `key` lo identifica.
Cuando el usuario lo desliza hasta el final, se ejecuta `onDismissed`, que recibe la dirección en que se deslizó; aquí solo imprime un mensaje.
Este ejemplo suelto es solo para ver la forma del widget: dentro de una lista real habría que quitar el elemento de los datos, como se muestra en el ejemplo personalizado.
Propiedades importantes
Propiedad	Qué hace	Ejemplo
`key`	Identificador único del elemento (obligatoria).	`key: ValueKey(item)`
`child`	El widget que se desliza (obligatoria).	`child: ListTile(...)`
`onDismissed`	Se llama cuando el elemento terminó de salir.	`onDismissed: (d) {...}`
`background`	Lo que se ve detrás mientras se desliza.	`background: Container(color: Colors.red)`
`secondaryBackground`	Fondo para el deslizamiento en la otra dirección.	`secondaryBackground: Container(...)`
`direction`	Limita hacia dónde se puede deslizar.	`direction: DismissDirection.endToStart`
`confirmDismiss`	Pregunta antes de descartar; si devuelve false, no se elimina.	`confirmDismiss: (d) async => true`
`dismissThresholds`	Qué tanto hay que deslizar para que cuente.	`dismissThresholds: {DismissDirection.endToStart: 0.6}`
Ejemplo personalizado
Un carrito de compras donde cada producto se elimina deslizando hacia la izquierda. Al eliminarlo aparece un mensaje con el botón "Deshacer" que lo devuelve a su posición original. Código completo para DartPad:
```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: CarritoCompras()));

class CarritoCompras extends StatefulWidget {
  const CarritoCompras({super.key});

  @override
  State<CarritoCompras> createState() => _CarritoComprasState();
}

class _CarritoComprasState extends State<CarritoCompras> {
  final List<String> _items = [
    'Plátano hartón',
    'Yuca',
    'Aguacate Hass',
    'Mora de Castilla',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi carrito'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: _items.isEmpty
          ? const Center(child: Text('El carrito está vacío'))
          : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return Dismissible(
                  key: ValueKey(item),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red[400],
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direccion) {
                    setState(() {
                      _items.removeAt(index);
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$item eliminado'),
                        action: SnackBarAction(
                          label: 'Deshacer',
                          onPressed: () {
                            setState(() {
                              _items.insert(index, item);
                            });
                          },
                        ),
                      ),
                    );
                  },
                  child: ListTile(
                    leading: const Icon(Icons.shopping_basket),
                    title: Text(item),
                  ),
                );
              },
            ),
    );
  }
}
```
La `key` usa el nombre del producto, que aquí es único. Con `direction: DismissDirection.endToStart` solo se puede deslizar de derecha a izquierda, y el `background` rojo con la caneca aparece alineado a la derecha mientras se desliza. En `onDismissed` primero se quita el elemento de `_items` con `setState` (la regla obligatoria) y después se muestra un SnackBar. Su botón "Deshacer" vuelve a insertar el producto en la misma posición.
Lo que hay que probar al romperlo: si en `onDismissed` no quito el producto de `_items`, aparece el error de que un Dismissible descartado sigue en el árbol. Si dos productos tienen la misma `key` (por ejemplo, dos "Yuca" en la lista), Flutter lanza un error de claves duplicadas. Con `direction: DismissDirection.endToStart`, deslizar hacia el otro lado no hace nada.
Dónde lo usaría en el proyecto del mercado campesino
En la pantalla del carrito o de los productos seleccionados. El comprador podría quitar un producto deslizándolo, y con el "Deshacer" evitaría perderlo por un deslizamiento accidental. Si más adelante el carrito se guarda en Firebase, el `onDismissed` también sería el lugar donde se llamaría al método que borra ese producto de la base de datos.
Fuentes y ayudas usadas
Documentación oficial: https://api.flutter.dev/flutter/widgets/Dismissible-class.html
Catálogo de widgets: https://docs.flutter.dev/ui/widgets
Probé los ejemplos en DartPad.
Usé inteligencia artificial (Claude) como apoyo para organizar la investigación y revisar el borrador del código.
---
3. SegmentedButton
Qué es y para qué sirve
SegmentedButton es un grupo de botones pegados uno al lado del otro, como una sola barra dividida en segmentos, donde el usuario elige una opción (o varias, si se configura). El segmento elegido se resalta con otro color y, por defecto, con una palomita.
Resuelve el problema de escoger entre pocas opciones relacionadas (tres o cuatro) mostrándolas todas a la vez, en lugar de esconderlas dentro de un menú desplegable o usar varios botones sueltos que el usuario no entiende como grupo.
Cuándo usarlo y cuándo no
Es buena opción para cambiar de vista o de modo (día / semana / mes), para escoger una unidad (libra / kilo) o para filtros cortos. No sirve cuando hay muchas opciones, porque no caben en el ancho de la pantalla; ahí es mejor un DropdownButton o una lista. Tampoco para navegar entre pantallas principales de la app, que es el trabajo de la barra de navegación.
Dos cosas que desconciertan al principio:
El tipo de dato de `selected` es un Set (conjunto), no un valor suelto. Por eso se escribe `selected: {unidad}` con llaves, incluso cuando solo se permite una opción.
El widget no recuerda la selección por sí solo: hay que guardarla en una variable de estado y actualizarla en `onSelectionChanged`.
Ejemplo mínimo
```dart
SegmentedButton<String>(
  segments: const <ButtonSegment<String>>[
    ButtonSegment(value: 'libra', label: Text('Libra')),
    ButtonSegment(value: 'kilo', label: Text('Kilo')),
  ],
  selected: {unidad},
  onSelectionChanged: (nuevo) {
    setState(() {
      unidad = nuevo.first;
    });
  },
)
```
Explicación del ejemplo
Cada `ButtonSegment` es una opción: `value` es el dato que representa y `label` es el texto que se ve.
`selected` indica qué opción está marcada ahora (la variable `unidad` debe existir en un StatefulWidget).
Cuando el usuario toca otro segmento, `onSelectionChanged` entrega el nuevo conjunto de seleccionados; como solo hay uno, se toma con `.first` y se guarda con `setState`.
Propiedades importantes
Propiedad	Qué hace	Ejemplo
`segments`	Lista de opciones, cada una un ButtonSegment (obligatoria).	`segments: [ButtonSegment(...)]`
`selected`	Conjunto de valores marcados (obligatoria).	`selected: {unidad}`
`onSelectionChanged`	Se ejecuta al tocar un segmento y recibe el nuevo Set.	`onSelectionChanged: (s) {...}`
`multiSelectionEnabled`	Permite marcar varios segmentos a la vez.	`multiSelectionEnabled: true`
`emptySelectionAllowed`	Permite que no haya ninguno seleccionado.	`emptySelectionAllowed: true`
`showSelectedIcon`	Muestra u oculta la palomita del seleccionado.	`showSelectedIcon: false`
`style`	Personaliza colores y forma de los botones.	`style: SegmentedButton.styleFrom(...)`
Ejemplo personalizado
Un selector de unidad de venta para un producto. El usuario escoge entre libra, kilo o arroba, y el precio mostrado abajo cambia según la unidad elegida. Código completo para DartPad:
```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: PantallaUnidad()));

enum Unidad { libra, kilo, arroba }

class PantallaUnidad extends StatefulWidget {
  const PantallaUnidad({super.key});

  @override
  State<PantallaUnidad> createState() => _PantallaUnidadState();
}

class _PantallaUnidadState extends State<PantallaUnidad> {
  Unidad _unidad = Unidad.libra;

  final Map<Unidad, int> _precios = {
    Unidad.libra: 2500,
    Unidad.kilo: 5000,
    Unidad.arroba: 62500,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tomate chonto'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Comprar por:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            SegmentedButton<Unidad>(
              segments: const <ButtonSegment<Unidad>>[
                ButtonSegment(
                  value: Unidad.libra,
                  label: Text('Libra'),
                  icon: Icon(Icons.scale),
                ),
                ButtonSegment(
                  value: Unidad.kilo,
                  label: Text('Kilo'),
                  icon: Icon(Icons.scale),
                ),
                ButtonSegment(
                  value: Unidad.arroba,
                  label: Text('Arroba'),
                  icon: Icon(Icons.inventory_2),
                ),
              ],
              selected: {_unidad},
              showSelectedIcon: false,
              onSelectionChanged: (seleccion) {
                setState(() {
                  _unidad = seleccion.first;
                });
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Precio por ${_unidad.name}: \$${_precios[_unidad]}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
```
En lugar de usar textos sueltos, las opciones se definen con un `enum` llamado Unidad, lo que evita errores de escritura. El Map `_precios` asocia cada unidad con su precio, y el texto de abajo consulta ese Map con la unidad seleccionada. `showSelectedIcon: false` quita la palomita para que se vean los íconos propios de cada segmento. Los precios del ejemplo son inventados, solo para la demostración.
Lo que hay que probar al romperlo: si dejo `selected` como un conjunto vacío (`{}`) sin activar `emptySelectionAllowed`, la app lanza un error de aserción. Si dejo `onSelectionChanged` vacío, tocar otro segmento no cambia nada, porque el widget no guarda la selección por sí solo. Si paso dos valores en `selected` sin activar `multiSelectionEnabled`, también falla.
Dónde lo usaría en el proyecto del mercado campesino
En la pantalla de detalle de un producto, para que el comprador elija en qué unidad lo quiere (libra, kilo, arroba o bulto) y vea el precio actualizado al instante. Como los campesinos venden en unidades distintas según el producto, las opciones del SegmentedButton podrían cambiar con cada uno. También serviría en la pantalla principal para filtrar entre "Todos", "Frutas" y "Verduras".
Fuentes y ayudas usadas
Documentación oficial: https://api.flutter.dev/flutter/material/SegmentedButton-class.html
Catálogo de widgets: https://docs.flutter.dev/ui/widgets
Probé los ejemplos en DartPad.
Usé inteligencia artificial (Claude) como apoyo para organizar la investigación y revisar el borrador del código.
---
Conclusión
Widget	Para qué lo usaría	Lo más importante que aprendí
ExpansionTile	Mostrar el detalle de un producto sin cambiar de pantalla	Maneja su propio estado de abierto/cerrado
Dismissible	Quitar productos del carrito deslizando	Necesita una `key` única y hay que borrar el dato en `onDismissed`
SegmentedButton	Elegir la unidad de venta de un producto	`selected` es un Set y la selección se guarda en una variable de estado
Los tres widgets resuelven problemas de interacción comunes sin tener que construir el comportamiento desde cero, y los tres encajan en pantallas que necesita una aplicación de mercado campesino.
