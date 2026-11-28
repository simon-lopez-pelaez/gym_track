Investigación de widgets de Flutter
Nombre del estudiante: Kevin Jhoan Jiménez González
Grupo: 602
Fecha: 28/11/2026

Mis widgets: SegmentedButton, FilterChip, Chip

Proyecto al que se aplican: FitTrack (gym_track), aplicación móvil de entrenamiento físico en Flutter y Dart con perfil (edad, altura, peso e IMC), menú principal (lugar de entrenamiento: gimnasio, casa o parque), horarios (días de la semana) y rutinas (grupo muscular y ejercicios).

---

### Widget 1: SegmentedButton

**Qué es y para qué sirve**

Es un botón de Material Design que permite elegir entre un conjunto pequeño de opciones. Cada opción es un "segmento" (`ButtonSegment`) con un valor propio. Por defecto solo se puede seleccionar un segmento a la vez, así que sirve para opciones que se excluyen entre sí. La documentación indica que se usa normalmente con 2 a 5 opciones.

**Cuándo usarlo**

Cuando el usuario debe elegir una sola opción entre pocas alternativas que siempre conviene tener visibles, como el lugar de entrenamiento (gimnasio, casa o parque).

**Cuándo no usarlo**

Cuando hay más de cinco opciones. En ese caso la documentación recomienda `FilterChip` o `ChoiceChip`. Tampoco sirve si solo hay una opción: ahí es mejor un `Checkbox` o un `Radio`.

**Error o confusión típica**

Esperar que el `SegmentedButton` recuerde por sí solo cuál segmento se eligió. No guarda su selección: la app debe actualizar la variable con `setState()` dentro de `onSelectionChanged`. Además, `selected` y `onSelectionChanged` trabajan con un `Set` (un conjunto), no con un valor suelto. Por eso se escribe `selected: {lugar}` y, para sacar el valor nuevo, `nuevo.first`.

**Ejemplo mínimo**

```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: Prueba()));

class Prueba extends StatefulWidget {
  const Prueba({super.key});

  @override
  State<Prueba> createState() => _PruebaState();
}

class _PruebaState extends State<Prueba> {
  String lugar = 'gimnasio';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SegmentedButton mínimo')),
      body: Center(
        child: SegmentedButton<String>(
          segments: const <ButtonSegment<String>>[
            ButtonSegment<String>(value: 'gimnasio', label: Text('Gimnasio')),
            ButtonSegment<String>(value: 'casa', label: Text('Casa')),
            ButtonSegment<String>(value: 'parque', label: Text('Parque')),
          ],
          selected: <String>{lugar},
          onSelectionChanged: (Set<String> nuevo) {
            setState(() {
              lugar = nuevo.first;
            });
          },
        ),
      ),
    );
  }
}
```

**Explicación del ejemplo**

Scaffold y AppBar forman la estructura básica de la pantalla.
La variable `lugar` guarda cuál opción está elegida.
`segments` es la lista de opciones. Cada `ButtonSegment` tiene un `value` (el dato que identifica la opción, que debe ser único) y un `label` (lo que se ve).
`selected` recibe un conjunto con el valor elegido: `{lugar}`.
`onSelectionChanged` se ejecuta cuando el usuario toca otro segmento y entrega el conjunto nuevo. Con `nuevo.first` se toma el único valor y `setState()` lo guarda y redibuja el widget.

**Propiedades importantes**

|Propiedad|Qué hace|Ejemplo de valor|
|----|----|----|
|segments|Lista de opciones (`ButtonSegment`). Es obligatoria y debe tener al menos una; se recomiendan de dos a cinco.|`[ButtonSegment(value: 'casa', label: Text('Casa'))]`|
|selected|Conjunto con los valores que están elegidos. Es obligatoria.|`{lugar}`|
|onSelectionChanged|Función que se ejecuta cuando el usuario cambia la selección. Si es null, todo el botón queda deshabilitado.|`(nuevo) { ... }`|
|showSelectedIcon|Si es true (valor por defecto), muestra una marca en el segmento elegido.|`false`|
|multiSelectionEnabled|Si es true permite elegir varios segmentos a la vez. Por defecto es false.|`true`|

**Ejemplo personalizado**

```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MenuPrincipal(),
    ));

enum Lugar { gimnasio, casa, parque }

class MenuPrincipal extends StatefulWidget {
  const MenuPrincipal({super.key});

  @override
  State<MenuPrincipal> createState() => _MenuPrincipalState();
}

class _MenuPrincipalState extends State<MenuPrincipal> {
  Lugar lugar = Lugar.gimnasio;

  @override
  Widget build(BuildContext context) {
    final String texto = switch (lugar) {
      Lugar.gimnasio => 'Hoy entrenas en el gimnasio',
      Lugar.casa => 'Hoy entrenas en casa',
      Lugar.parque => 'Hoy entrenas en el parque',
    };
    final IconData icono = switch (lugar) {
      Lugar.gimnasio => Icons.fitness_center,
      Lugar.casa => Icons.home_outlined,
      Lugar.parque => Icons.park_outlined,
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF2EDE4),
      appBar: AppBar(
        title: const Text('FitTrack'),
        backgroundColor: const Color(0xFF2C3359),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Dónde vas a entrenar?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SegmentedButton<Lugar>(
              expandedInsets: EdgeInsets.zero,
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: const Color(0xFF2C3359),
                selectedForegroundColor: Colors.white,
              ),
              segments: const <ButtonSegment<Lugar>>[
                ButtonSegment<Lugar>(
                  value: Lugar.gimnasio,
                  label: Text('Gimnasio'),
                  icon: Icon(Icons.fitness_center),
                ),
                ButtonSegment<Lugar>(
                  value: Lugar.casa,
                  label: Text('Casa'),
                  icon: Icon(Icons.home_outlined),
                ),
                ButtonSegment<Lugar>(
                  value: Lugar.parque,
                  label: Text('Parque'),
                  icon: Icon(Icons.park_outlined),
                ),
              ],
              selected: <Lugar>{lugar},
              onSelectionChanged: (Set<Lugar> nuevo) {
                setState(() {
                  lugar = nuevo.first;
                });
              },
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: Icon(icono, color: const Color(0xFF2C3359)),
                title: Text(texto),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**Explicación del ejemplo personalizado**

Los lugares se definen con un `enum` (Lugar), así que la app no puede guardar un valor inválido como "playa". Esto va de la mano con la regla RN-04 del proyecto, que pide que toda rutina esté asociada a un lugar válido (gimnasio, casa o parque).
`SegmentedButton<Lugar>` usa el enum como tipo de valor; por eso `selected` es un `Set<Lugar>`.
`expandedInsets: EdgeInsets.zero` hace que el botón ocupe todo el ancho disponible, y `showSelectedIcon: false` quita la marca para que se vean los íconos propios de cada segmento.
`SegmentedButton.styleFrom` cambia el color del segmento elegido usando el azul marino y el blanco de la paleta del proyecto.
El `switch` calcula el texto y el ícono de la tarjeta según el lugar elegido, y `setState()` la actualiza cada vez que cambia la selección.

**Dónde lo usaría en FitTrack**

En el menú principal, para que el usuario elija el lugar donde va a entrenar (gimnasio, casa o parque). El README del proyecto pide exactamente esas tres opciones, y como son pocas y excluyentes, un `SegmentedButton` las deja visibles en una sola fila, sin abrir menús.

**Cómo agregarlo a FitTrack**

Copia el `enum Lugar` a un archivo del modelo y el `SegmentedButton<Lugar>` a la pantalla del menú principal, dentro de un `StatefulWidget`. Dentro de `onSelectionChanged`, además del `setState()`, guarda el lugar elegido en la base de datos local (SQLite) para que se conserve al cerrar la app, y úsalo en la pantalla de rutinas para filtrar los ejercicios.

**Fuentes y ayudas usadas**
Documentación oficial: https://api.flutter.dev/flutter/material/SegmentedButton-class.html
Documentación oficial (constructor): https://api.flutter.dev/flutter/material/SegmentedButton/SegmentedButton.html
Requisitos del proyecto: README de https://github.com/simon-lopez-pelaez/gym_track
Pruebas realizadas: [completa aquí: por ejemplo, probé los ejemplos en DartPad].
Ayudas utilizadas: usé IA (Claude) para buscar la documentación, aclarar la explicación y redactar los ejemplos adaptados al proyecto.

---

### Widget 2: FilterChip

**Qué es y para qué sirve**

Es una etiqueta (chip) de Material Design que el usuario puede tocar para marcarla o desmarcarla. Funciona como un `Checkbox`, pero con un aspecto más compacto y claro, porque cada opción se ve como una pastilla con su texto. Se usa para filtrar contenido o para elegir varias opciones a la vez.

**Cuándo usarlo**

Cuando el usuario puede elegir varias opciones de un grupo y conviene mostrarlas todas juntas en poco espacio, como los días de la semana en que va a entrenar.

**Cuándo no usarlo**

Cuando solo se puede elegir una opción: para eso la documentación indica usar `ChoiceChip`. Si son pocas opciones y excluyentes (de dos a cinco), un `SegmentedButton` queda más ordenado.

**Error o confusión típica**

Esperar que el `FilterChip` cambie de estado solo al tocarlo. Igual que el `Checkbox`, no guarda su propio estado: el valor de `selected` lo decide la app. Si en `onSelected` no se actualiza la variable con `setState()`, la pastilla se ve igual aunque el usuario la toque. Además, `onSelected` es obligatorio: si se pone en null, el chip queda deshabilitado.

**Ejemplo mínimo**

```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: Prueba()));

class Prueba extends StatefulWidget {
  const Prueba({super.key});

  @override
  State<Prueba> createState() => _PruebaState();
}

class _PruebaState extends State<Prueba> {
  bool seleccionado = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FilterChip mínimo')),
      body: Center(
        child: FilterChip(
          label: const Text('Lunes'),
          selected: seleccionado,
          onSelected: (bool valor) {
            setState(() {
              seleccionado = valor;
            });
          },
        ),
      ),
    );
  }
}
```

**Explicación del ejemplo**

Scaffold y AppBar forman la estructura básica de la pantalla.
La variable `seleccionado` guarda si el chip está marcado (true) o no (false).
`label` es el texto que se muestra dentro del chip.
`selected` le dice al chip cómo dibujarse: marcado o sin marcar.
`onSelected` se ejecuta cuando el usuario lo toca y recibe el valor nuevo (`valor`). `setState()` lo guarda en `seleccionado` y vuelve a dibujar el chip.

**Propiedades importantes**

|Propiedad|Qué hace|Ejemplo de valor|
|----|----|----|
|label|Contenido principal del chip, normalmente un `Text`. Es obligatoria.|`Text('Lunes')`|
|selected|Indica si el chip está seleccionado. Por defecto es false.|`seleccionado`|
|onSelected|Función que se ejecuta cuando el chip cambia entre seleccionado y no seleccionado. Es obligatoria; si es null, el chip queda deshabilitado.|`(valor) { ... }`|
|selectedColor|Color de fondo cuando el chip está seleccionado.|`Color(0xFFF2BE5C)`|
|showCheckmark|Indica si se muestra una marca cuando el chip está seleccionado.|`false`|
|checkmarkColor|Color de la marca de selección.|`Color(0xFF2C3359)`|

**Ejemplo personalizado**

```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Horarios(),
    ));

class Horarios extends StatefulWidget {
  const Horarios({super.key});

  @override
  State<Horarios> createState() => _HorariosState();
}

class _HorariosState extends State<Horarios> {
  static const List<String> dias = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  final Set<String> seleccionados = {};

  @override
  Widget build(BuildContext context) {
    final List<String> elegidos = dias.where(seleccionados.contains).toList();
    final String resumen = elegidos.isEmpty
        ? 'Aún no has elegido días'
        : 'Entrenas ${elegidos.length} ${elegidos.length == 1 ? 'día' : 'días'}: ${elegidos.join(', ')}';

    return Scaffold(
      backgroundColor: const Color(0xFFF2EDE4),
      appBar: AppBar(
        title: const Text('Horarios'),
        backgroundColor: const Color(0xFF2C3359),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Qué días vas a entrenar?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: dias.map((String dia) {
                return FilterChip(
                  label: Text(dia),
                  selected: seleccionados.contains(dia),
                  selectedColor: const Color(0xFFF2BE5C),
                  checkmarkColor: const Color(0xFF2C3359),
                  onSelected: (bool valor) {
                    setState(() {
                      if (valor) {
                        seleccionados.add(dia);
                      } else {
                        seleccionados.remove(dia);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text(resumen),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: seleccionados.isEmpty
                    ? null
                    : () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Horario guardado')),
                        );
                      },
                child: const Text('Guardar horario'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**Explicación del ejemplo personalizado**

La lista `dias` tiene los siete días y el conjunto `seleccionados` (un `Set`) guarda cuáles eligió el usuario; un `Set` evita que un día quede repetido.
`dias.map(...).toList()` crea un `FilterChip` por cada día, y `Wrap` los acomoda en filas, pasando a la línea siguiente cuando no caben.
En `onSelected`, si el valor nuevo es true se agrega el día al conjunto y si es false se quita; `setState()` redibuja la pantalla.
`selectedColor` y `checkmarkColor` usan el amarillo dorado y el azul marino de la paleta del proyecto.
El resumen se arma con `dias.where(seleccionados.contains)`, para que los días salgan siempre en el orden de la semana aunque se hayan marcado en desorden.
El botón "Guardar horario" tiene `onPressed: null` mientras no haya ningún día elegido, lo que lo deja deshabilitado.

**Dónde lo usaría en FitTrack**

En la pantalla de horarios, para que el usuario marque los días de la semana en los que va a entrenar (historia de usuario HU-03). Son siete opciones y se pueden elegir varias, justo el caso en el que `SegmentedButton` ya no es recomendable y `FilterChip` sí. También ayuda con la regla RN-01, que dice que no se pueden ver rutinas si antes no se configuró el horario: el botón deshabilitado evita guardar un horario vacío.

**Cómo agregarlo a FitTrack**

Copia la lista `dias`, el conjunto `seleccionados` y el `Wrap` con los `FilterChip` a la pantalla de horarios. Al presionar "Guardar horario", guarda los días elegidos en la base de datos local (SQLite) y, al abrir la pantalla, carga los días guardados dentro de `seleccionados` para que los chips aparezcan ya marcados.

**Fuentes y ayudas usadas**
Documentación oficial: https://api.flutter.dev/flutter/material/FilterChip-class.html
Documentación oficial (ChoiceChip, para elección única): https://api.flutter.dev/flutter/material/ChoiceChip-class.html
Requisitos del proyecto: README de https://github.com/simon-lopez-pelaez/gym_track
Pruebas realizadas: [completa aquí: por ejemplo, probé los ejemplos en DartPad].
Ayudas utilizadas: usé IA (Claude) para buscar la documentación, aclarar la explicación y redactar los ejemplos adaptados al proyecto.

---

### Widget 3: Chip

**Qué es y para qué sirve**

Es una etiqueta compacta de Material Design que muestra un dato corto: un atributo, un texto, una entidad o una acción. Puede llevar un ícono o avatar antes del texto y, si se le da la función `onDeleted`, muestra un botón para borrarla. Sirve para mostrar información breve de forma ordenada, como "Pecho" o "Gimnasio".

**Cuándo usarlo**

Cuando se quiere mostrar información corta como etiqueta, por ejemplo el día, el lugar y el grupo muscular de una rutina.

**Cuándo no usarlo**

Cuando el usuario debe poder marcar o desmarcar la etiqueta: ahí se usa `FilterChip` (varias opciones) o `ChoiceChip` (una sola). Tampoco es buena idea para textos largos, porque el chip está pensado para contenido corto.

**Error o confusión típica**

Esperar que el `Chip` se pueda tocar o seleccionar. El `Chip` solo muestra información (y puede borrarse con `onDeleted`); no tiene `selected` ni `onSelected`. Si se necesita que el usuario lo marque, hay que cambiarlo por un `FilterChip` o un `ChoiceChip`.

**Ejemplo mínimo**

```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: Prueba()));

class Prueba extends StatelessWidget {
  const Prueba({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chip mínimo')),
      body: const Center(
        child: Chip(
          avatar: Icon(Icons.fitness_center),
          label: Text('Pecho'),
        ),
      ),
    );
  }
}
```

**Explicación del ejemplo**

Scaffold y AppBar forman la estructura básica de la pantalla.
`Chip` es el widget que investigué. Es un `StatelessWidget` porque solo muestra información y no cambia cuando el usuario lo toca.
`label` es el texto principal del chip y es obligatorio.
`avatar` es el widget que aparece antes del texto; aquí se usa un ícono.
Como todos los valores son constantes, el widget se escribe con `const`.

**Propiedades importantes**

|Propiedad|Qué hace|Ejemplo de valor|
|----|----|----|
|label|Contenido principal del chip, normalmente un `Text`. Es obligatoria.|`Text('Pecho')`|
|avatar|Widget que se muestra antes del texto, normalmente un ícono o un `CircleAvatar`.|`Icon(Icons.fitness_center)`|
|backgroundColor|Color de fondo del chip.|`Color(0xFFDAEDE2)`|
|labelStyle|Estilo del texto del chip.|`TextStyle(fontWeight: FontWeight.bold)`|
|onDeleted|Si se da una función, el chip muestra un botón para borrarlo y la ejecuta al tocarlo.|`() { ... }`|

**Ejemplo personalizado**

```dart
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Rutinas(),
    ));

class Ejercicio {
  final String nombre;
  final int series;
  final int repeticiones;

  const Ejercicio(this.nombre, this.series, this.repeticiones);
}

const List<Ejercicio> ejercicios = [
  Ejercicio('Press de banca', 4, 10),
  Ejercicio('Aperturas con mancuernas', 3, 12),
  Ejercicio('Fondos en paralelas', 3, 8),
];

class Rutinas extends StatelessWidget {
  const Rutinas({super.key});

  Widget _etiqueta(IconData icono, String texto) {
    return Chip(
      avatar: Icon(icono, size: 18, color: const Color(0xFF2C3359)),
      label: Text(texto),
      backgroundColor: const Color(0xFFDAEDE2),
      side: BorderSide.none,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2EDE4),
      appBar: AppBar(
        title: const Text('Rutina de hoy'),
        backgroundColor: const Color(0xFF2C3359),
        foregroundColor: Colors.white,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _etiqueta(Icons.calendar_today, 'Lunes'),
                _etiqueta(Icons.fitness_center, 'Gimnasio'),
                _etiqueta(Icons.accessibility_new, 'Pecho'),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: ejercicios.length,
              itemBuilder: (context, index) {
                final Ejercicio e = ejercicios[index];
                return Card(
                  child: ListTile(
                    title: Text(e.nombre),
                    subtitle: Text(
                      '${e.series} series × ${e.repeticiones} repeticiones',
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
```

**Explicación del ejemplo personalizado**

Los ejercicios vienen de una clase `Ejercicio` y una lista `ejercicios`, en lugar de textos escritos a mano; `ListView.builder` crea una tarjeta por cada ejercicio.
El método `_etiqueta` evita repetir código: recibe un ícono y un texto y devuelve un `Chip` con el mismo estilo (fondo menta claro de la paleta del proyecto, sin borde gracias a `side: BorderSide.none`).
Los tres chips (día, lugar y grupo muscular) se acomodan con `Wrap`, que los pasa a la línea siguiente si no caben en pantallas angostas.
`CrossAxisAlignment.stretch` hace que el `Wrap` ocupe todo el ancho y quede alineado a la izquierda.
Los chips no se pueden tocar porque solo informan; si se quisiera que el usuario cambie el día o el lugar, habría que usar `FilterChip` o `SegmentedButton`.

**Dónde lo usaría en FitTrack**

En la parte superior de la pantalla de rutinas, para mostrar el día actual, el lugar de entrenamiento elegido y el grupo muscular que toca trabajar. El README del proyecto describe esa pantalla justamente con esos tres datos arriba y la lista de ejercicios debajo.

**Fuentes y ayudas usadas**
Documentación oficial: https://api.flutter.dev/flutter/material/Chip-class.html
Documentación oficial (constructor): https://api.flutter.dev/flutter/material/Chip/Chip.html
Documentación oficial: https://api.flutter.dev/flutter/material/FilterChip-class.html
Requisitos del proyecto: README de https://github.com/simon-lopez-pelaez/gym_track
Pruebas realizadas: probé los ejemplos en DartPad.
Ayudas utilizadas: usé IA (Claude) para buscar la documentación, aclarar la explicación y redactar los ejemplos adaptados al proyecto e investigué por mi cuenta en otras webs de internet.