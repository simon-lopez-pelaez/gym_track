<!--
Secciones para pegar en docs/definicion.md: 10, 11, 12, 14, 15 y 16.
Lo que dice [COMPLETAR] o [VERIFICAR] se confirma contra el código antes de entregar.
-->

## 10. Modelo de datos

### Entidades

| Entidad | Qué representa | Campos principales | Dónde vive |
|---|---|---|---|
| Usuario | La persona que usa la app y su rol. | id (el UID de Firebase Authentication), nombre, correo, rol (normal o administrador), y los datos del perfil: edad, altura y peso [VERIFICAR campos reales] | Firebase Authentication (cuenta) y Firestore (perfil y rol) |
| Membresía Premium | Si el usuario tiene Premium activo. | Usuario al que pertenece y estado de la membresía [VERIFICAR campos reales] | Firestore |
| DiaPlan | Un día del plan semanal del usuario. | dia (1 = lunes a 7 = domingo), activo, grupo (GrupoMuscular, opcional), lugar (Lugar, opcional) | Firestore |
| Ejercicio | Un ejercicio que el administrador carga. | id, nombre, grupo, lugar, series, repeticiones, descripcion, consejos | Firestore |
| Entrenador | Un entrenador que ofrece servicios. | id, nombre, especialidad, anios, telefono, descripcion, incluyeRutina, incluyeDieta, horario | Firestore |
| Oferta | Un plan o producto de la tienda. | id, titulo, descripcion, tipo (TipoOferta), precioNormal, descuentoGeneral, descuentoPremium, gratisPremium, etiquetaPromo, beneficios, activa [VERIFICAR con oferta.dart] | Firestore |
| GrupoMuscular | Enumeración de grupos. | pecho, espalda, pierna, brazo, hombro, abdomen | En el código |
| Lugar | Enumeración de lugares. | gimnasio, casa, parque | En el código |
| TipoOferta | Enumeración de tipos de oferta. | Rutinas, Alimentación, Productos | En el código |

### Relaciones

```mermaid
erDiagram
    USUARIO ||--o| MEMBRESIA_PREMIUM : tiene
    USUARIO ||--o{ DIA_PLAN : configura
    DIA_PLAN }o--o{ EJERCICIO : "coincide por grupo y lugar"

    USUARIO {
        string id PK
        string nombre
        string correo
        string rol
    }
    MEMBRESIA_PREMIUM {
        string usuarioId FK
        bool activa
    }
    DIA_PLAN {
        int dia
        bool activo
        string grupo
        string lugar
    }
    EJERCICIO {
        string id PK
        string nombre
        string grupo
        string lugar
        int series
        int repeticiones
        string descripcion
        string consejos
    }
    ENTRENADOR {
        string id PK
        string nombre
        string especialidad
        int anios
        string telefono
        string descripcion
        bool incluyeRutina
        bool incluyeDieta
        string horario
    }
    OFERTA {
        string id PK
        string titulo
        string descripcion
        string tipo
        double precioNormal
        double descuentoGeneral
        double descuentoPremium
        bool gratisPremium
        string etiquetaPromo
        bool activa
    }
```

- Un día del plan no apunta a un ejercicio por identificador: la rutina de hoy se arma cruzando el **grupo y el lugar** del día con los ejercicios que tienen el mismo grupo y lugar.
- Entrenador y Oferta no dependen de ningún usuario: los carga el administrador y los ven todos.
- Lo que depende de cada usuario (plan, perfil y membresía) [VERIFICAR si el plan se guarda por usuario o es uno solo].

## 11. Pantallas y mapa de navegación

### Pantallas

| ID | Pantalla | Quién la usa | Qué hace | Se llega desde |
|---|---|---|---|---|
| P-01 | Login | Todos, sin sesión | Inicia sesión con correo y contraseña. | Al abrir la app; cerrar sesión |
| P-02 | Registro | Todos, sin sesión | Crea una cuenta con nombre, correo y contraseña. | P-01 |
| P-03 | Inicio | Normal, Premium, Admin | Saludo, clima, rutina de hoy, accesos y ofertas destacadas. | P-01; barra de navegación |
| P-04 | Rutina de hoy | Normal, Premium, Admin | Lista los ejercicios que tocan hoy según el plan. | P-03; barra de navegación (Entrenar) |
| P-05 | Detalle de ejercicio | Normal, Premium, Admin | Series, repeticiones, descripción y consejos. | P-04 |
| P-06 | Mi plan semanal | Normal, Premium, Admin | Elige los días de entrenamiento, el grupo y el lugar de cada uno. | P-03; P-04 (cuando no hay plan) |
| P-07 | Tienda Premium | Normal, Premium, Admin | Ofertas activas con filtro por tipo y precio según el usuario. | P-03; barra de navegación (Premium) |
| P-08 | Detalle de oferta | Normal, Premium, Admin | Descripción, beneficios y los tres precios de la oferta. | P-07; P-03 |
| P-09 | Entrenadores | Normal, Premium, Admin | Lista de entrenadores y sus servicios. | P-03; P-07 |
| P-10 | Detalle de entrenador | Normal, Premium, Admin | Datos del entrenador; el contacto solo se ve con Premium. | P-09 |
| P-11 | Hazte Premium | Usuario normal | Simula la suscripción Premium (no se cobra). | P-07; P-08; P-10; P-12 |
| P-12 | Perfil | Normal, Premium, Admin | Datos personales, IMC, tema y cierre de sesión. | Barra de navegación (Perfil) |
| P-13 | Panel Admin | Administrador | Entrada a la gestión de ejercicios, entrenadores y ofertas. | Barra de navegación (Admin) |
| P-14 | Lista Admin | Administrador | Lista de elementos con editar, eliminar y crear. | P-13 |
| P-15 | Formulario Admin | Administrador | Crea o edita un ejercicio, un entrenador o una oferta. | P-14 |

### Mapa de navegación

```mermaid
flowchart TD
    P01[P-01 Login] --> P03[P-03 Inicio]
    P01 --> P02[P-02 Registro]
    P02 -->|cuenta creada| P01

    P03 --> P04[P-04 Rutina de hoy]
    P04 --> P05[P-05 Detalle de ejercicio]
    P04 -.->|sin plan| P06[P-06 Mi plan semanal]
    P03 --> P06

    P03 --> P07[P-07 Tienda Premium]
    P07 --> P08[P-08 Detalle de oferta]
    P03 --> P09[P-09 Entrenadores]
    P09 --> P10[P-10 Detalle de entrenador]

    P07 -.->|usuario normal| P11[P-11 Hazte Premium]
    P08 -.->|usuario normal| P11
    P10 -.->|usuario normal| P11
    P12[P-12 Perfil] -.->|usuario normal| P11
    P03 --> P12
    P12 -->|cerrar sesion| P01

    P03 -->|solo admin| P13[P-13 Panel Admin]
    P13 --> P14[P-14 Lista Admin]
    P14 --> P15[P-15 Formulario Admin]
    P15 --> P14
```

Las líneas punteadas son los caminos hacia Premium, solo para el usuario normal. La barra de navegación (Inicio, Entrenar, Premium y Perfil, más Admin solo para el administrador) permite pasar entre P-03, P-04, P-07, P-12 y P-13 sin seguir el resto del mapa.

## 12. Mockup

Las imágenes están en `docs/mockup/`, una por pantalla.

### P-01 Login
![P-01 Login](mockup/p01-login.png)

Cabecera con el logo, campos de correo y contraseña (con botón para ver la contraseña) y el botón «Iniciar sesión». Si las credenciales fallan, aparece el mensaje en rojo «Correo o contraseña incorrectos».

### P-02 Registro
![P-02 Registro](mockup/p02-registro.png)

Formulario con nombre, correo, contraseña y confirmación. Las validaciones salen en rojo bajo cada campo. Al crear la cuenta se vuelve al login con el aviso «Cuenta creada, inicia sesión».

### P-03 Inicio
![P-03 Inicio](mockup/p03-inicio.png)

Saludo con el nombre, la insignia Premium si corresponde y el clima de Envigado. Muestra el grupo que toca hoy con el botón «Ver mi rutina», los accesos a entrenadores, plan y tienda, y las ofertas destacadas.

### P-04 Rutina de hoy
![P-04 Rutina de hoy](mockup/p04-rutina-de-hoy.png)

Chips con el día, el grupo y el lugar, y la lista de ejercicios con sus series y repeticiones. Si hoy es descanso muestra «Hoy es día de descanso»; si no hay plan, invita a configurarlo.

### P-05 Detalle de ejercicio
![P-05 Detalle de ejercicio](mockup/p05-detalle-de-ejercicio.png)

Tarjeta visual con el nombre y chips de grupo y lugar. Debajo, dos tarjetas con las series y las repeticiones, y otra con la descripción y los consejos.

### P-06 Mi plan semanal
![P-06 Mi plan semanal](mockup/p06-mi-plan-semanal.png)

Siete filas, de lunes a domingo, cada una con un interruptor «Entreno». Al activar un día se eligen su grupo muscular y su lugar con chips, y «Guardar plan» lo guarda.

### P-07 Tienda Premium
![P-07 Tienda Premium](mockup/p07-tienda-premium.png)

Banner dorado «Hazte Premium» o «Eres Premium», botón «Ver entrenadores» y chips de filtro (Todos, Rutinas, Alimentación, Productos). Cada oferta muestra su precio tachado y el precio final según el usuario.

### P-08 Detalle de oferta
![P-08 Detalle de oferta](mockup/p08-detalle-de-oferta.png)

Tarjeta con el ícono y la etiqueta promocional, el título, la descripción y los beneficios. La zona de precios compara el precio normal, el de promoción y el Premium, y el botón «Obtener» confirma con «Plan agregado».

### P-09 Entrenadores
![P-09 Entrenadores](mockup/p09-entrenadores.png)

Lista de tarjetas con la inicial del entrenador, su especialidad, sus años de experiencia y chips de servicios. Para el usuario normal aparece «Contacto Premium» con un candado.

### P-10 Detalle de entrenador
![P-10 Detalle de entrenador](mockup/p10-detalle-de-entrenador.png)

Cabecera con el nombre, la especialidad y la experiencia, más la descripción y los servicios. La tarjeta de contacto está bloqueada para el usuario normal, con el botón dorado «Desbloquear con Premium»; el Premium ve el teléfono y puede copiarlo.

### P-11 Hazte Premium
![P-11 Hazte Premium](mockup/p11-hazte-premium.png)

Cabecera dorada con el precio mensual, la lista de beneficios y el botón «Suscribirme». Aclara que es una simulación sin cobro; al terminar muestra «¡Ya eres Premium!».

### P-12 Perfil
![P-12 Perfil](mockup/p12-perfil.png)

Datos del usuario (edad, altura y peso), tarjeta con el IMC y su clasificación, interruptor de tema oscuro, y los botones de editar, Hazte Premium (solo usuario normal) y cerrar sesión. El IMC es informativo, no un diagnóstico.

### P-13 Panel Admin
![P-13 Panel Admin](mockup/p13-panel-admin.png)

Tres tarjetas grandes, Ejercicios, Entrenadores y Ofertas, cada una con su descripción, su contador y el botón «Administrar». Solo la ve el administrador.

### P-14 Lista Admin
![P-14 Lista Admin](mockup/p14-lista-admin.png)

Lista de los elementos de un tipo, con botones para editar y eliminar. Al eliminar pide confirmación («¿Eliminar este elemento?») y el botón «+» crea uno nuevo.

### P-15 Formulario Admin
![P-15 Formulario Admin](mockup/p15-formulario-admin.png)

Formulario para crear o editar, con los campos propios de cada tipo (ejercicio, entrenador u oferta), interruptores y errores en rojo. Tiene los botones «Guardar» y «Cancelar».

## 14. Arquitectura técnica y navegación implementada

### Entorno

| Elemento | Valor |
|---|---|
| Flutter | [COMPLETAR] |
| Dart | [COMPLETAR] |
| Plataforma | Android |
| Backend | Firebase: proyecto `gym-track` (Authentication y Firestore) |
| Editor | [COMPLETAR, por ejemplo VS Code] |

### Paquetes

[COMPLETAR contra `pubspec.yaml`: la columna Paquete debe coincidir con las dependencias reales.]

| Para qué | Paquete |
|---|---|
| Conexión con Firebase | firebase_core |
| Cuenta e inicio de sesión | firebase_auth |
| Datos en la nube | cloud_firestore |
| Base de datos local | [COMPLETAR] |
| Preferencias (tema) | [COMPLETAR] |
| Almacenamiento seguro de la sesión | [COMPLETAR] |
| Consumo de la API | [COMPLETAR] |
| Notificaciones | [COMPLETAR] |

### Estructura de carpetas

```
lib/
├── main.dart                  arranque de la app y rutas
├── domain/
│   ├── entities/              Usuario, DiaPlan, Ejercicio, Entrenador, Oferta y enumeraciones
│   ├── failures/              Falla: el tipo de error propio de la app
│   ├── repositories/          contratos de cada repositorio
│   └── use_cases/             observar, guardar y borrar cada tipo de dato
├── data/
│   ├── api/                   consumo de la API REST
│   ├── dtos/                  traducción entre la nube y las entidades
│   ├── firestore/             repositorios de Firestore y Authentication
│   ├── repositories/          repositorios falsos para pruebas y la fuente reactiva
│   └── sqlite/                copia local de los datos
├── presentation/
│   ├── auth/  inicio/  perfil/        login, registro, inicio y perfil
│   ├── entrenar/  plan/               rutina de hoy, detalle de ejercicio y plan semanal
│   ├── entrenadores/  premium/        entrenadores, tienda, ofertas y Hazte Premium
│   ├── admin/                         administración de ejercicios, entrenadores y ofertas
│   ├── core/  tema/  widgets/         estados de pantalla, tema claro y oscuro, componentes comunes
└── preview/                   vistas previas para probar pantallas sueltas
```

Cada pantalla tiene un ViewModel en una carpeta `view_models/` junto a ella. Las dependencias apuntan hacia el dominio: la presentación y los datos conocen el dominio, y el dominio no conoce a nadie. Qué repositorio hay detrás de cada contrato se decide en `main.dart`.

### Rutas

[COMPLETAR contra `main.dart`: las filas con [COMPLETAR] dependen de archivos que escribió otro integrante.]

| Ruta | Pantalla y archivo | Se llega desde | Qué recibe |
|---|---|---|---|
| [COMPLETAR] | P-01 Login: `lib/presentation/auth/` [COMPLETAR archivo] | Al abrir la app sin sesión | Casos de uso de autenticación [COMPLETAR] |
| [COMPLETAR] | P-02 Registro: `lib/presentation/auth/` [COMPLETAR archivo] | P-01 | Casos de uso de registro [COMPLETAR] |
| [COMPLETAR] | P-03 Inicio: `lib/presentation/inicio/` [COMPLETAR archivo] | P-01; barra de navegación | [COMPLETAR] |
| [COMPLETAR] | P-04 Rutina de hoy: `lib/presentation/entrenar/rutina_pantalla.dart` | P-03; barra de navegación | ObservarEjercicios y ObservarPlan |
| Sin nombre (push) | P-05 Detalle de ejercicio: `lib/presentation/entrenar/detalle_ejercicio_pantalla.dart` | P-04 | El ejercicio elegido |
| `/plan` | P-06 Mi plan semanal: `lib/presentation/plan/plan_pantalla.dart` | P-03; P-04 | Casos de uso del plan [COMPLETAR] |
| [COMPLETAR] | P-07 Tienda Premium: `lib/presentation/premium/tienda_pantalla.dart` | P-03; barra de navegación | ObservarOfertas y esPremium |
| Sin nombre (push) | P-08 Detalle de oferta: `lib/presentation/premium/detalle_oferta_pantalla.dart` | P-07 | La oferta elegida y esPremium |
| `/entrenadores` [VERIFICAR] | P-09 Entrenadores: `lib/presentation/entrenadores/entrenadores_pantalla.dart` | P-03; P-07 | ObservarEntrenadores y esPremium |
| Sin nombre (push) | P-10 Detalle de entrenador: `lib/presentation/entrenadores/detalle_entrenador_pantalla.dart` | P-09 | El entrenador elegido y esPremium |
| `/hazte-premium` | P-11 Hazte Premium: `lib/presentation/premium/hazte_premium_pantalla.dart` | P-07; P-08; P-10; P-12 | ActivarPremium |
| [COMPLETAR] | P-12 Perfil: `lib/presentation/perfil/` [COMPLETAR archivo] | Barra de navegación | [COMPLETAR] |
| [COMPLETAR] | P-13 Panel Admin: `lib/presentation/admin/` [COMPLETAR archivo] | Barra de navegación (solo admin) | [COMPLETAR] |
| [COMPLETAR] | P-14 Lista Admin: `admin_ejercicios_pantalla.dart`, `admin_entrenadores_pantalla.dart` y `admin_ofertas_pantalla.dart`, en `lib/presentation/admin/` | P-13 | Casos de uso de observar, guardar y borrar de cada tipo |
| Sin nombre (push) | P-15 Formulario Admin: `formulario_ejercicio_pantalla.dart`, `formulario_entrenador_pantalla.dart` y `formulario_oferta_pantalla.dart`, en `lib/presentation/admin/` | P-14 | El ViewModel de la lista y el elemento a editar (vacío al crear) |

Las pantallas de detalle y los formularios se abren con `Navigator.push` y reciben lo que muestran por el constructor. El acceso a las pantallas de administración requiere el rol de administrador [VERIFICAR dónde se aplica la guardia de rol].

## 15. Almacenamiento: nube y local

[VERIFICAR cada fila contra el código antes de entregar.]

| Dato | Dónde se guarda | Por qué | Sin conexión |
|---|---|---|---|
| Cuenta del usuario | Firebase Authentication | Identidad central y recuperable. | La sesión sigue abierta. |
| Token de sesión | Almacenamiento seguro [VERIFICAR] | Es una credencial. | Funciona igual. |
| Perfil y rol | Firestore | El rol decide qué ve el usuario y las reglas lo usan. | Se usa lo último guardado [VERIFICAR]. |
| Edad, altura y peso | [COMPLETAR: Firestore o solo local] | Son datos personales sensibles. | [COMPLETAR] |
| Plan semanal | Firestore, con copia en SQLite [VERIFICAR] | Pertenece a cada usuario; la copia permite ver la rutina sin internet. | Se consulta la copia. No se puede guardar un plan nuevo. |
| Ejercicios | Firestore, con copia en SQLite [VERIFICAR] | Los carga el administrador y los ven todos. | Se consulta la copia. |
| Entrenadores | Firestore, con copia en SQLite [VERIFICAR] | Los carga el administrador y los ven todos. | Se consulta la copia. |
| Ofertas | Firestore, con copia en SQLite [VERIFICAR] | Cambian a menudo y deben llegar en vivo a todos. | Se consulta la copia. |
| Membresía Premium | Firestore | Define los precios y el contacto de entrenadores. | Se usa lo último guardado. No se puede suscribir. |
| Tema claro u oscuro | Preferencias locales [VERIFICAR] | Es un ajuste personal y pequeño. | Funciona igual. |
| Clima de Inicio | API REST [COMPLETAR cuál]; no se guarda | Es un dato público que cambia todo el tiempo. | [COMPLETAR: último dato con aviso o sin clima]. |

## 16. Aportes por integrante

Esta tabla debe coincidir con el historial real de GitHub.

| Integrante | Aportes principales | Evidencia |
|---|---|---|
| Kevin | Pantallas de Entrenadores y su detalle, Tienda Premium, Detalle de oferta, Hazte Premium y administración de ofertas, con sus ViewModels. README, `.env.example`, mockups y las secciones de este documento. | Ramas `feature/kevin-entrenadores`, `feature/kevin-tienda-premium`, `feature/kevin-admin-ofertas` y `docs/kevin-readme-mockup`; [COMPLETAR números de PR]; commits en `lib/presentation/entrenadores/`, `lib/presentation/premium/` y `lib/presentation/admin/` |
| Pacho | Autenticación con Firebase y perfil en Firestore, dominio de ofertas y membresía Premium, tema claro y oscuro, conexión de Firebase y `main`, pantallas de login y registro con sus ViewModels, repositorio de ejercicios con Firestore. [VERIFICAR] | Ramas `feature/pacho-dominio-y-tema`, `feature/pacho-tema-y-main`, `feature/pacho-auth` y `feature/pacho-menu-y-perfil`; [COMPLETAR números de PR] |
| Simón | Pantallas de rutina de hoy, detalle de ejercicio, plan semanal y administración de ejercicios y entrenadores, repositorios falsos y fuente reactiva. [VERIFICAR] | Rama `feat/pantallas-rutina-plan-admin`; [COMPLETAR números de PR y commits] |
