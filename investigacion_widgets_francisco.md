Investigación de 3 widgets de Flutter
Programación Móvil - Institución Universitaria de Envigado (IUE)
Estudiante: Francisco Alexander Peñuela Rodríguez
Fecha: 28 de noviembre de 2026

Widgets: FilterChip, RefreshIndicator y Badge. Los ejemplos usan datos inventados de un mercado campesino y se pueden pegar en DartPad.

======================================
1. FilterChip
======================================

Qué es
Una etiqueta pequeña con forma de píldora que el usuario marca o desmarca con un toque. Cuando está marcada cambia de color y muestra una palomita. Se pueden marcar varias a la vez, por eso se usa para filtrar listas.

Cuándo usarlo
Para filtros de un catálogo (categorías, etiquetas) donde se pueden combinar varias opciones. No sirve si solo se puede elegir una opción (ahí es mejor ChoiceChip o SegmentedButton) ni si hay muchísimas opciones.

Propiedades principales
- label: el texto del chip (obligatoria).
- selected: si está marcado o no. Debe venir de una variable de estado, porque el chip no recuerda su valor.
- onSelected: se ejecuta al tocarlo y recibe un bool. Si es null, el chip queda deshabilitado.
- selectedColor: color de fondo cuando está marcado.
- avatar: ícono o widget pequeño al inicio.
- showCheckmark: muestra u oculta la palomita.

Ejemplo: filtrar productos por categoría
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

Cómo funciona
Se crea un FilterChip por cada categoría. Las categorías marcadas se guardan en un Set llamado _activas. En cada build se arma la lista visibles: si no hay filtros se muestra todo, y si hay, se filtra con where. Wrap acomoda los chips en varias líneas si no caben. Si se quita el setState de onSelected, el chip no cambia al tocarlo.

Dónde lo usaría
En la pantalla del catálogo, encima de la lista de productos, para que el comprador vea solo las categorías que le interesan.

Documentación: https://api.flutter.dev/flutter/material/FilterChip-class.html

======================================
2. RefreshIndicator
======================================

Qué es
Un widget que envuelve una lista y le agrega el gesto de "jalar para actualizar". Al arrastrar hacia abajo desde el inicio aparece un círculo de progreso y se ejecuta una función que normalmente recarga los datos.

Cuándo usarlo
En pantallas con datos que cambian: precios, pedidos, noticias. No tiene sentido en contenido fijo ni en pantallas que no se desplazan.

Propiedades principales
- onRefresh: función que devuelve un Future (obligatoria). El círculo gira hasta que el Future termina.
- child: el contenido desplazable, por ejemplo un ListView (obligatoria).
- color: color del círculo de progreso.
- backgroundColor: fondo del círculo.
- displacement: qué tan abajo se detiene el círculo mientras carga.

Ejemplo: actualizar la lista de precios del día
```dart
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

// Solo para poder arrastrar con el mouse en DartPad.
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

Cómo funciona
_actualizar es el método que recibe onRefresh. Espera dos segundos para simular una consulta a un servidor y luego cambia los precios y la hora. El if (!mounted) return evita usar setState si el usuario ya salió de la pantalla. AlwaysScrollableScrollPhysics permite arrastrar aunque la lista sea corta; sin esa línea, en Android y escritorio el gesto no funciona con pocos elementos. Si onRefresh no espera nada, el círculo desaparece al instante. La clase _ConMouse solo sirve para probar con el mouse en DartPad.

Dónde lo usaría
En la pantalla de precios del día o en el catálogo, para que el comprador traiga los valores más recientes. Si los productos se consultan a una base de datos, ahí se volvería a hacer la consulta.

Documentación: https://api.flutter.dev/flutter/material/RefreshIndicator-class.html

======================================
3. Badge
======================================

Qué es
Una insignia pequeña que se coloca en la esquina de otro widget. Puede mostrar un número o texto corto, o solo un punto si no tiene label. Es típica sobre el ícono del carrito o de notificaciones.

Cuándo usarlo
Para contadores (carrito, mensajes sin leer) o para marcar algo nuevo. No sirve para información larga. Existe desde Flutter 3.7; en versiones más viejas da error.

Propiedades principales
- child: el widget sobre el que se coloca la insignia.
- label: el contenido de la insignia. Si no se da, se muestra un punto.
- isLabelVisible: muestra u oculta la insignia.
- backgroundColor y textColor: colores de la insignia.
- alignment y offset: ajustan su posición.
- Badge.count(count: 3, child: ...): versión corta que recibe directamente un número.

Ejemplo: contador del carrito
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

Cómo funciona
_cantidad guarda cuántos productos hay en el carrito. Cada botón "+" la aumenta con setState y el Badge la muestra en su label. Con isLabelVisible: _cantidad > 0 la insignia solo aparece cuando hay productos; sin esa propiedad se vería un 0 con el carrito vacío. La papelera pone el contador en cero y la insignia desaparece. Si se quita el label, se muestra solo un punto.

Dónde lo usaría
Sobre el ícono del carrito en la barra superior, para que el comprador vea cuántos productos lleva sin abrir el carrito.

Documentación: https://api.flutter.dev/flutter/material/Badge-class.html

======================================
Conclusión
======================================

- FilterChip: sirve para filtrar el catálogo por categorías. El valor de selected debe venir de una variable de estado.
- RefreshIndicator: sirve para actualizar los precios arrastrando. onRefresh debe devolver un Future y el hijo debe poder desplazarse.
- Badge: sirve para mostrar el número de productos del carrito. Se oculta con isLabelVisible y el número lo maneja una variable de estado.
