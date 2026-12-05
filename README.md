# Gym Track

Aplicación móvil de entrenamiento físico hecha con Flutter y Firebase.

**Integrantes:** Kevin, Simón y Pacho [COMPLETAR nombres completos]

## Descripción

Gym Track ayuda a organizar los entrenamientos desde el celular: cada persona crea su perfil, configura su plan semanal (días, grupo muscular y lugar) y ve la rutina que le toca hoy. Una membresía Premium, simulada y sin cobro, desbloquea precios exclusivos y el contacto de los entrenadores. Un administrador gestiona los ejercicios, los entrenadores y las ofertas, y los cambios llegan en vivo a todos los usuarios.

[COMPLETAR captura]

<!-- Ejemplo cuando exista la imagen: ![Pantalla de inicio](docs/mockup/p03-inicio.png) -->

## Versiones

| Herramienta | Versión |
|---|---|
| Flutter | [COMPLETAR salida de `flutter --version`] |
| Dart | [COMPLETAR salida de `flutter --version`] |
| Plataforma probada | Android |

Las dependencias están en `pubspec.yaml` con sus versiones fijadas.

## Cómo ejecutar

```bash
flutter pub get
flutter run
```

**Antes de `flutter run` hay que generar la configuración de Firebase** (siguiente sección). Sin ese paso la app no compila, porque el código importa `lib/firebase_options.dart`, que no está en el repositorio.

## Configuración de Firebase

La app usa Firebase Authentication y Firestore. Los archivos con la configuración del proyecto **no se suben al repositorio**: cada persona los genera en su computador con FlutterFire CLI.

### Requisitos

- Una cuenta de Google con acceso al proyecto de Firebase `gym-track`.
- Node.js, para instalar Firebase CLI.

### Pasos

1. Instala Firebase CLI y FlutterFire CLI:

   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```

   En Windows, si el comando `flutterfire` no se reconoce, agrega la carpeta `%LOCALAPPDATA%\Pub\Cache\bin` a la variable de entorno `PATH` y abre una terminal nueva.

2. Inicia sesión con la cuenta que tiene acceso al proyecto:

   ```bash
   firebase login
   ```

3. En la raíz del proyecto, genera la configuración:

   ```bash
   flutterfire configure
   ```

4. Cuando lo pida, elige el proyecto **gym-track** y marca solo la plataforma **android**.

5. Ejecuta de nuevo `flutter pub get` y `flutter run`.

### Qué archivos se generan y por qué no se suben

| Archivo | Para qué sirve | ¿Se sube a Git? |
|---|---|---|
| `lib/firebase_options.dart` | Datos de conexión de la app con el proyecto Firebase. | No |
| `android/app/google-services.json` | Configuración de Firebase para Android. | No |
| `firebase.json` | Registro de lo que `flutterfire configure` configuró. | No |

Los tres están en `.gitignore`. El archivo `.env.example` lista los nombres de los datos de configuración, sin valores, para que se sepa qué hace falta. Los valores reales los genera `flutterfire configure` y nunca se escriben en el repositorio.

### Si no tienes acceso al proyecto gym-track

Crea un proyecto propio en la [consola de Firebase](https://console.firebase.google.com), activa **Authentication** con el método correo y contraseña y **Firestore Database**, y elige ese proyecto en el paso 4. Las reglas de Firestore del equipo están en [COMPLETAR ruta del archivo de reglas, por ejemplo `firestore.rules`].

## Usuarios de ejemplo

Para entrar a la app durante la sustentación. Son cuentas de prueba creadas solo para este proyecto.

| Rol | Correo | Contraseña |
|---|---|---|
| Usuario normal | [COMPLETAR correo de prueba] | [COMPLETAR contraseña de prueba] |
| Usuario Premium | [COMPLETAR correo de prueba] | [COMPLETAR contraseña de prueba] |
| Administrador | [COMPLETAR correo de prueba] | [COMPLETAR contraseña de prueba] |

## Documentación

El documento de definición (alcance, modelo de datos, pantallas, mockups, arquitectura, almacenamiento y aportes) está en [docs/definicion.md](docs/definicion.md).

## Estructura del código

```
lib/
├── domain/        entidades, casos de uso y contratos de repositorio (Dart puro)
├── data/          repositorios: Firestore, SQLite, API y datos falsos para pruebas
└── presentation/  pantallas y ViewModels
```
