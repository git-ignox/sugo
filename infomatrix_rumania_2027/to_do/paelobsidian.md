# Ajustes de Registro, Navegación y Aulas

Este plan detalla las soluciones para los tres problemas reportados: unificar la pantalla de registro, restringir la navegación para profesores y solucionar/diagnosticar por qué no se pueden crear aulas.

## User Review Required

> [!IMPORTANT]
> **Datos del estudiante al registrarse**: Al simplificar el registro a **una sola pantalla** (`pantalla_acceso.dart`), omitiremos pedir "Edad" y "Año Escolar" en el primer paso para no saturar el formulario de registro con email/contraseña. Se usarán valores por defecto y podrán cambiarlos luego en el Perfil. ¿Estás de acuerdo con solo pedir el Nombre Completo y el Rol para crear la cuenta rápidamente?

## Proposed Changes

### 1. Unificar la Pantalla de Creación de Cuenta
Actualmente, el usuario se registraba con email/password y luego la app lo enviaba a `configuracion_perfil.dart` (la pantalla "antigua") para llenar el nombre, edad, avatar, etc.
- **Cambio en `pantalla_acceso.dart`**:
  - Agregaremos el campo de **Nombre Completo**.
  - Al completar el registro, en lugar de navegar a `/setup`, la app creará internamente el `PerfilUsuario` (con el rol y nombre dados, y valores por defecto para lo demás) y guardará los datos en Firestore de inmediato.
  - El usuario será llevado directamente a la pantalla principal sin pasos intermedios.
  - Eliminar el uso obligatorio de `configuracion_perfil.dart` durante el flujo de registro (solo se usará para editar el perfil después).

### 2. Navegación Exclusiva para Profesores
El profesor no debería ver las lecciones infantiles ni el mapa.
- **Cambio en `pantalla_principal.dart`**:
  - Leeremos el rol del usuario cargado.
  - Si `rol == 'profesor'`:
    - Ocultaremos el `BottomNavigationBar` completamente.
    - El cuerpo principal será exclusivamente la `PantallaAulasCentral`.
    - Solo verá su AppBar (con su perfil) y el administrador de aulas.
  - Si `rol == 'estudiante'`:
    - Mantendrá el `BottomNavigationBar` con las opciones (Inicio, Mapa, Aulas).

### 3. Solución al Error de "No me deja crear clase"
Probablemente Firestore esté denegando el permiso (Firebase Rules) o haya un error silencioso en la validación.
- **Cambio en `aulas_firestore.dart`**:
  - Modificaré el método `crearAula` para que, en caso de excepción, retorne el mensaje exacto del error en lugar de un genérico `null`.
- **Cambio en `pantalla_aulas_central.dart`**:
  - En la vista del profesor, el `SnackBar` mostrará el error devuelto por Firebase (ej. "PERMISSION_DENIED" o error de red), para que sepamos exactamente qué está fallando si vuelve a ocurrir. (O si era un bug lógico mío, esto lo revelará y corregirá).

## Verification Plan

### Automated Tests
- Compilar la app localmente con `flutter run`.

### Manual Verification
1. **Flujo de Registro**: Al darle "Registrar", seleccionar "Profesor", ingresar Nombre, Email y Password y confirmar que va directo a las clases sin pasar por el Setup.
2. **Navegación Profesor**: Al entrar como profesor, confirmar que NO hay barra de navegación inferior.
3. **Creación de Clase**: Intentar crear una clase y verificar que se crea con éxito, o leer el motivo exacto del error en el SnackBar.
Plataforma para Docente: Gestión de Aula
Este plan detalla la arquitectura inicial para el nuevo sistema de la plataforma docente, permitiendo a los profesores gestionar niveles, visualizar a sus alumnos y organizar eventos globales.

User Review Required
IMPORTANT

Estructura del Aula: Para no saturar la pantalla principal, propongo que cuando un profesor toque una de sus clases en la lista, se abra un Dashboard del Aula específico con un menú de pestañas (Tabs) inferiores exclusivo para esa clase, reemplazando el chat directo actual. ¿Estás de acuerdo con este diseño?

Open Questions
WARNING

Para diseñar exactamente lo que necesitas, por favor aclárame los siguientes puntos:

Creación de Niveles: ¿El profesor construirá los problemas matemáticos desde cero (ej: ingresar "2+2=4") o simplemente habilitará/asignará niveles que ya existen en el Árbol de Habilidades general de Sugo Math?
Visualización de Alumnos: Al ver a los alumnos de la clase, ¿qué métricas quieres ver a primera vista? (Ej: Nivel actual, Puntos/XP, Última conexión, Estrellas ganadas).
Eventos Globales: ¿Qué función exacta cumplen los "Global events"? ¿Son notificaciones de texto, torneos entre clases, multiplicadores de XP para todos durante el fin de semana, o retos especiales?
Proposed Changes
Estructura Visual (Frontend)
Para organizar las nuevas funcionalidades, crearemos una vista unificada (PantallaDashboardAula) que contenga múltiples pestañas.

[NEW] lib/vista/aula/pantalla_dashboard_aula.dart
Será el nuevo punto de entrada al tocar una clase. Contendrá un Scaffold con un BottomNavigationBar interno con 4 secciones:

Muro: El chat actual (ChatAulaIntegrado), para anuncios y conversación.
Estudiantes: Lista interactiva de los alumnos inscritos.
Misiones / Niveles: Donde el profesor crea y visualiza los niveles asignados a esta clase.
Eventos: Panel de control para lanzar eventos globales.
[NEW] lib/vista/aula/pestana_estudiantes.dart
Se encargará de consultar en Firestore los datos reales de los IDs de estudiantes en aula.estudiantesIds.
Mostrará una tabla o lista premium (estilo gamificado) ordenando a los alumnos por rendimiento o XP.
[NEW] lib/vista/aula/pestana_niveles.dart
Interfaz interactiva donde el profesor puede presionar un botón fab (+) para "Crear Nivel" o "Asignar Misión".
Mostrará el estado de los niveles (ej. cuántos alumnos ya lo completaron).
[NEW] lib/vista/aula/pestana_eventos.dart
Interfaz para activar "Global Events".
Mostrará eventos activos e historial de eventos terminados.
Modificaciones en el Backend (Firestore)
[MODIFY] lib/modelo/entidades/aula_virtual.dart
Expandir el modelo para soportar sub-colecciones o campos para asignaciones y eventos.
[MODIFY] lib/modelo/repositorios/impl_firebase/aulas_firestore.dart
Añadir obtenerPerfilesEstudiantes(List<String> ids) para traer los avatares y XP de los niños.
Añadir métodos crearNivelAula() y lanzarEventoGlobal().
[MODIFY] lib/vista/aula/pantalla_aulas_central.dart
Cambiar la navegación del ListTile del profesor. En vez de ir a PantallaChatAula, ahora navegará a PantallaDashboardAula.
Verification Plan
Manual Verification
Navegación: Entrar como Profesor, tocar una clase y verificar que aparece el nuevo Dashboard con 4 pestañas.
Mockups de UI: Antes de conectar la base de datos compleja, armaremos la UI con datos simulados (estudiantes de prueba, niveles falsos) para que puedas aprobar la estética de cristal (glassmorphism) y la experiencia de usuario.Plataforma para Docente: Gestión de Aula
Este plan detalla la arquitectura para el nuevo sistema de la plataforma docente. Permitirá a los profesores construir un árbol de niveles personalizado, visualizar los rankings de sus alumnos y organizar eventos globales estilo torneos.

User Review Required
IMPORTANT

Constructor de Niveles (Árbol Personalizado): El profesor podrá crear niveles partiendo de una estructura predeterminada ("Nivel 1"). Cada nivel funcionará como un "Nodo". Al tocar el nivel, se desplegará una tarjeta para rellenar las preguntas. Un botón de "+ Agregar conexión" creará un nivel hijo enlazado al anterior, permitiendo armar rutas de aprendizaje a medida.

Open Questions
WARNING

Excelente dirección con los torneos y el constructor de niveles. Para poder armar las bases de datos correctas, por favor aclárame:

Límites de Conexiones (Ramas): Al crear un nivel hijo, ¿Cuál es el máximo de rutas (conexiones) que puede tener un solo nivel padre? (Para mantener el diseño visual isométrico o de árbol, recomendaría un máximo de 2 o 3 caminos alternativos por nivel. ¿Te parece bien?).
Tipos de Preguntas: Cuando el profesor "rellena con las preguntas" en la pestaña expandible del nivel, ¿el profesor escribirá literalmente la ecuación (ej. "5 x 8 = 40") o solo elegirá el tema y el nivel de dificultad y la app generará las preguntas automáticamente?
Dinámica de Torneos: En los torneos (especialmente por parejas), ¿cómo ganan los alumnos? ¿Gana la pareja que resuelve más rápido un nivel específico asignado, o ganan quienes junten más XP sumada durante el fin de semana?
Proposed Changes
1. Dashboard del Aula (Navegación Base)
[NEW] lib/vista/aula/pantalla_dashboard_aula.dart
Estructura principal con pestañas inferiores exclusivas para el aula seleccionada.
Secciones: Muro (Avisos), Ranking (Alumnos), Constructor (Niveles), Torneos (Eventos).
2. Constructor de Niveles (Árbol)
[NEW] lib/vista/aula/pestana_constructor_niveles.dart
Interfaz interactiva para gestionar los niveles del aula.
Nivel Predeterminado: Siempre inicia con un "Nivel 1" base.
Formulario Expandible: Un acordeón o panel expansible para agregar/editar las preguntas de ese nivel.
Botón Conexión: Permite ramificar la ruta creando un Nivel 2 dependiente del 1. Mostraremos un pequeño diagrama visual de cómo queda el árbol.
3. Visualización de Alumnos (Rankings)
[NEW] lib/vista/aula/pestana_estudiantes_ranking.dart
Tabla de clasificación de los alumnos de la clase.
Dos vistas intercambiables (Toggles):
Ranking de XP: Ordenados por su experiencia total en el juego.
Ranking de Niveles: Ordenados por cantidad de misiones completadas dentro de esta clase específica.
4. Eventos Globales (Torneos)
[NEW] lib/vista/aula/pestana_torneos.dart
Creador de Torneos con modalidades:
Individual: Competencia de todos contra todos.
Equipos / Parejas al Azar: El sistema tomará a los alumnos inscritos y formará parejas aleatoriamente utilizando lógica desde Firestore.
Leaderboard en vivo del torneo activo.
Modificaciones en Backend (Firestore)
[MODIFY] lib/modelo/entidades/aula_virtual.dart
Nueva estructura NodoNivelAula para soportar el árbol personalizado (Id, Preguntas, Hijos/Conexiones).
Nueva estructura TorneoAula para los eventos (Activo, Modalidad, Parejas Asignadas).
[MODIFY] lib/modelo/repositorios/impl_firebase/aulas_firestore.dart
guardarArbolNiveles(String aulaId, List<NodoNivelAula> arbol): Sincroniza las conexiones del profesor.
crearTorneoParejas(String aulaId): Algoritmo para mezclar alumnos y asignar los equipos.
obtenerRankingAula(): Consultas ordenadas por xpTotal y nivelesCompletados.
Verification Plan
Manual Verification
Constructor de Árbol: El profesor crea el Nivel 1, lo expande, añade un set de preguntas, pulsa "+ agregar conexión" y crea el Nivel 2.
Emparejamiento Aleatorio: Al crear un Torneo por Parejas, el sistema verifica el número de estudiantes de la clase y devuelve pares únicos, manejando correctamente si hay un alumno impar (ej. equipo de 3 o juega solo con multiplicador).
Cambio de Rankings: Entrar a la pestaña de estudiantes y confirmar que al cambiar entre "XP" y "Niveles", la lista se reordena correctamente de mayor a menor.