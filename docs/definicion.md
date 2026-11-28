# 📋 Especificación de Requerimientos y Diseño Técnico

Este documento contiene la especificación completa de objetivos, alcance, reglas de negocio, historias de usuario, casos de uso y diseño conceptual para la *Aplicación Móvil de Entrenamiento Físico*.

---

## 📌 1. Introducción
Este proyecto consiste en el desarrollo de una aplicación móvil de entrenamiento físico, construida en *Flutter y Dart, que permite a un usuario registrar sus datos personales y corporales, organizar sus días de entrenamiento y consultar rutinas de ejercicio según el lugar donde va a entrenar (gimnasio, casa o parque*).

La aplicación usa una base de datos local para guardar la información del usuario y de sus rutinas de manera permanente.

---

## 🔍 2. Problemática
Hoy en día, una persona que quiere empezar a entrenar sin pagar un entrenador personal tiene dos caminos:
1. Seguir rutinas genéricas en internet que no consideran su edad, peso, estatura ni objetivos.
2. Inscribirse en un gimnasio, donde tampoco recibe un plan personalizado a menos que pague un servicio adicional.

No existe una forma sencilla de tener, desde el celular, una rutina organizada por días y ajustada a los datos del propio cuerpo, sin importar si esa persona entrena en el gimnasio, en casa o al aire libre.

> 💡 *Enfoque del proyecto:* Durante el curso se construye el lado del usuario que entrena: el registro de sus datos, el cálculo de su condición corporal, la organización de sus días de entrenamiento y la asignación de rutinas según el lugar elegido.

---

## 🎯 3. Objetivos y Métricas de Éxito

### 3.1 Objetivo General
Desarrollar una aplicación móvil en *Flutter y Dart* que permita a un usuario registrar sus datos corporales, calcular su índice de masa corporal, organizar sus días de entrenamiento y acceder a rutinas de ejercicio según el lugar donde entrena, con el fin de ofrecer una herramienta simple y personalizada para el seguimiento de su actividad física.

### 3.2 Objetivos Específicos
* *Pantalla de Perfil:* Diseñar e implementar una sección donde el usuario ingrese sus datos personales (nombre, edad, altura, peso) y visualice el cálculo automático de su índice de masa corporal (IMC).
* *Menú Principal:* Diseñar e implementar un menú que le permita al usuario elegir el lugar donde va a entrenar (gimnasio, casa o parque) y acceder desde ahí a las demás funciones de la aplicación.
* *Gestión de Horarios:* Implementar una sección de horarios donde el usuario defina los días de la semana en los que va a entrenar.
* *Módulo de Rutinas:* Implementar una sección de rutinas que muestre al usuario, según el día y el lugar elegido, el grupo muscular que le corresponde trabajar y los ejercicios asociados.
* *Persistencia Local:* Integrar una base de datos local que almacene de forma persistente los datos del perfil, los horarios y las rutinas del usuario, sin depender de conexión a internet.
* *Escalabilidad Futura:* Dejar planteada, aunque no desarrollada por completo, la opción de alimentación como una función premium para una futura versión del proyecto.

### 3.3 Objetivo Medible
> Que un usuario registre sus datos corporales (*edad, altura, peso) y obtenga, en menos de **2 minutos*, la rutina asignada al día que le corresponde entrenar, sin salir de la aplicación.

### 3.4 Métricas de Éxito
1. *Tiempo de Configuración:* Tiempo transcurrido entre que el usuario abre su perfil por primera vez y llega a ver la rutina del día correspondiente. *Meta:* Menos de 2 minutos.
2. *Precisión de Horarios:* El *100% de las rutinas mostradas* deben coincidir estrictamente con el día que el usuario configuró en su horario.

---

## 🚫 4. Restricciones

### 4.1 Fijas e Innegociables
* *Tecnología:* Flutter y Dart para la parte visual y de lógica; pruebas finales en un dispositivo Android.
* *Tiempo:* El cronograma estricto definido para el desarrollo del curso.
* *Equipo:* El número de integrantes asignado para el proyecto.

### 4.2 Ya Resueltas / Simuladas
* *Pagos:* Sin pasarela de pago real. La opción premium de alimentación, si se llega a implementar, se simula; no hay cobro real.
* *Contenido de Rutinas:* Sin integración con un entrenador humano real ni con un gimnasio externo; las rutinas se cargan manualmente en la base de datos por el equipo de desarrollo.

### 4.3 Privacidad y Datos Sensibles
> [!WARNING]
> Los datos corporales del usuario (*peso, altura, edad*) se guardan únicamente en la base de datos local del dispositivo. No se envían a ningún servidor externo, ya que son datos personales de salud y el proyecto no cuenta con un backend en la nube.

---

## 👥 5. Stakeholders
* *El Usuario (Deportista):* Usa la aplicación para registrar sus datos, definir sus horarios y consultar sus rutinas.
* *El Entrenador / Experto en Rutinas:* No usa la aplicación directamente. Aporta el conocimiento técnico de entrenamiento físico para estructurar los ejercicios (series, repeticiones, grupos musculares) que el equipo de desarrollo cargará en la base de datos.
* *El Gimnasio / Entrenador Físico Externo:* No usa la aplicación. Actúa como un actor indirecto interesado en evaluar si la app complementa sus servicios o compite con ellos.

---

## 📐 6. Alcance del Proyecto

### ✅ Incluye
* *Perfil de usuario:* Registro de nombre, edad, altura y peso, con cálculo automático del índice de masa corporal (IMC).
* *Menú principal:* Con las opciones de lugar de entrenamiento: gimnasio, casa o parque.
* *Horarios:* Selección de los días de la semana en que el usuario va a entrenar.
* *Rutinas:* Asignación de un grupo muscular (pecho, espalda, brazo, pierna, etc.) a cada día configurado.

### ❌ No Incluye
* Opción de alimentación premium desarrollada por completo (queda mencionada como idea futura).
* Cobro real de cualquier función premium o pasarelas de pago.
* Comunicación directa o chats con un entrenador real dentro de la aplicación.
* Sincronización con dispositivos externos (relojes inteligentes, bandas de frecuencia cardíaca, etc.).

---

## 🧠 7. Conceptos del Dominio y Reglas de Negocio

### 7.1 Conceptos del Dominio
* *Usuario:* Persona que se registra en la aplicación y usa sus datos corporales para entrenar.
* *Perfil:* Conjunto de datos personales y corporales de un usuario: edad, altura, peso e IMC calculado.
* *Horario:* Los días de la semana que el usuario define para entrenar.
* *Lugar de Entrenamiento:* El sitio donde el usuario va a hacer ejercicio: gimnasio, casa o parque.
* *Rutina:* Conjunto de ejercicios agrupados por grupo muscular o tipo de entrenamiento, asignado a un día específico del horario.
* *Ejercicio:* Unidad más pequeña dentro de una rutina, con nombre, series y repeticiones.

> *Relación Principal:* Un Usuario tiene un Perfil, define un Horario y sigue Rutinas compuestas por Ejercicios, organizadas según el Lugar de entrenamiento que elija.

### 7.2 Reglas de Negocio (RN)

| Código | Regla de Negocio | Descripción |
| :--- | :--- | :--- |
| *RN-01* | Prerrequisito de Horario | Un usuario no puede ver rutinas asignadas a un día si antes no ha configurado su horario de entrenamiento. |
| *RN-02* | Validación para Cálculo de IMC | El índice de masa corporal solo se puede calcular si el usuario ha ingresado su altura y su peso de manera válida en el perfil. |
| *RN-03* | Acceso a Módulo Alimentario | La opción de alimentación solo está disponible para usuarios con cuenta premium (funcionalidad simulada). |
| *RN-04* | Integridad de la Rutina | Toda rutina debe estar asociada obligatoriamente a un grupo muscular y a un lugar de entrenamiento válido (gimnasio, casa o parque). |

---

## 🎬 8. Arquitectura del Sistema: Actores

* *Usuario / Deportista (Actor Principal):* Interactúa directamente con la interfaz y todas las pantallas: perfil, menú principal, horarios y rutinas.
* *Base de Datos Local - SQLite (Actor de Sistema):* Componente de software no humano. Participa de forma pasiva guardando y entregando la información del perfil, los horarios y las rutinas de manera persistente cada vez que el usuario abre la aplicación.

---

## 📝 9. Historias de Usuario (HU)

### HU-01 — Registrar datos corporales
> *Como* usuario  
> *Quiero* registrar mis datos corporales (edad, altura, peso)  
> *Para* que la aplicación calcule mi índice de masa corporal y conozca mi punto de partida.

### HU-02 — Elegir lugar de entrenamiento
> *Como* usuario  
> *Quiero* elegir el lugar donde voy a entrenar (gimnasio, casa o parque)  
> *Para* ver rutinas que se ajusten específicamente a ese entorno.

### HU-03 — Definir días de entrenamiento
> *Como* usuario  
> *Quiero* definir los días de la semana en que voy a entrenar  
> *Para* que la aplicación me muestre de forma automática la rutina correspondiente a cada día elegido.

### HU-04 — Consultar la rutina del día
> *Como* usuario  
> *Quiero* ver la rutina asignada al día actual con sus respectivos ejercicios  
> *Para* saber qué grupo muscular trabajar sin necesidad de planificarlo yo mismo.

---

## ⚙️ 10. Casos de Uso Detalles

### Caso de Uso 1: Registrar datos del perfil
* *Actor:* Usuario.
* *Precondición:* El usuario abre la aplicación por primera vez y no tiene un perfil creado todavía.
* *Flujo Principal:*
  1. La aplicación muestra el formulario de perfil vacío (nombre, edad, altura, peso).
  2. El usuario ingresa sus datos.
  3. El usuario hace clic en guardar perfil.
  4. La aplicación calcula el índice de masa corporal y lo despliega dinámicamente junto con los datos guardados.
* *Excepción:* Si el usuario deja algún campo vacío o ingresa un valor no numérico en altura o peso, la aplicación muestra un mensaje de error en pantalla y bloquea la acción de guardado hasta corregir la entrada.

### Caso de Uso 2: Consultar la rutina del día
* *Actor:* Usuario.