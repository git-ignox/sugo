# Plataforma para Docente: Gestión de Aula

Este plan detalla la arquitectura para el nuevo sistema de la plataforma docente. Permitirá a los profesores construir un árbol de niveles personalizado, visualizar los rankings de sus alumnos y organizar eventos globales estilo torneos.

## User Review Required

> [!IMPORTANT]
> **Constructor de Niveles (Árbol Personalizado)**: El profesor podrá crear niveles partiendo de una estructura predeterminada ("Nivel 1"). Cada nivel funcionará como un "Nodo". Al tocar el nivel, se desplegará una tarjeta para **rellenar las preguntas**. Un botón de **"+ Agregar conexión"** creará un nivel hijo enlazado al anterior, permitiendo armar rutas de aprendizaje a medida.

## Open Questions

> [!WARNING]
> Excelente dirección con los torneos y el constructor de niveles. Para poder armar las bases de datos correctas, por favor aclárame:
> 
> 1. **Límites de Conexiones (Ramas)**: Al crear un nivel hijo, ¿Cuál es el máximo de rutas (conexiones) que puede tener un solo nivel padre? (Para mantener el diseño visual isométrico o de árbol, recomendaría un máximo de 2 o 3 caminos alternativos por nivel. ¿Te parece bien?).
> 2. **Tipos de Preguntas**: Cuando el profesor "rellena con las preguntas" en la pestaña expandible del nivel, ¿el profesor escribirá literalmente la ecuación (ej. "5 x 8 = 40") o solo elegirá el *tema* y el nivel de dificultad y la app generará las preguntas automáticamente?
> 3. **Dinámica de Torneos**: En los torneos (especialmente por parejas), ¿cómo ganan los alumnos? ¿Gana la pareja que resuelve más rápido un nivel específico asignado, o ganan quienes junten más XP sumada durante el fin de semana?

## Proposed Changes

### 1. Dashboard del Aula (Navegación Base)
#### [NEW] `lib/vista/aula/pantalla_dashboard_aula.dart`
- Estructura principal con pestañas inferiores exclusivas para el aula seleccionada.
- Secciones: **Muro** (Avisos), **Ranking** (Alumnos), **Constructor** (Niveles), **Torneos** (Eventos).

### 2. Constructor de Niveles (Árbol)
#### [NEW] `lib/vista/aula/pestana_constructor_niveles.dart`
- Interfaz interactiva para gestionar los niveles del aula.
- **Nivel Predeterminado**: Siempre inicia con un "Nivel 1" base.
- **Formulario Expandible**: Un acordeón o panel expansible para agregar/editar las preguntas de ese nivel.
- **Botón Conexión**: Permite ramificar la ruta creando un Nivel 2 dependiente del 1. Mostraremos un pequeño diagrama visual de cómo queda el árbol.

### 3. Visualización de Alumnos (Rankings)
#### [NEW] `lib/vista/aula/pestana_estudiantes_ranking.dart`
- Tabla de clasificación de los alumnos de la clase.
- Dos vistas intercambiables (Toggles):
  - **Ranking de XP**: Ordenados por su experiencia total en el juego.
  - **Ranking de Niveles**: Ordenados por cantidad de misiones completadas dentro de *esta clase específica*.

### 4. Eventos Globales (Torneos)
#### [NEW] `lib/vista/aula/pestana_torneos.dart`
- Creador de Torneos con modalidades:
  - **Individual**: Competencia de todos contra todos.
  - **Equipos / Parejas al Azar**: El sistema tomará a los alumnos inscritos y formará parejas aleatoriamente utilizando lógica desde Firestore.
- Leaderboard en vivo del torneo activo.

### Modificaciones en Backend (Firestore)
#### [MODIFY] `lib/modelo/entidades/aula_virtual.dart`
- Nueva estructura `NodoNivelAula` para soportar el árbol personalizado (Id, Preguntas, Hijos/Conexiones).
- Nueva estructura `TorneoAula` para los eventos (Activo, Modalidad, Parejas Asignadas).

#### [MODIFY] `lib/modelo/repositorios/impl_firebase/aulas_firestore.dart`
- `guardarArbolNiveles(String aulaId, List<NodoNivelAula> arbol)`: Sincroniza las conexiones del profesor.
- `crearTorneoParejas(String aulaId)`: Algoritmo para mezclar alumnos y asignar los equipos.
- `obtenerRankingAula()`: Consultas ordenadas por `xpTotal` y `nivelesCompletados`.

## Verification Plan

### Manual Verification
1. **Constructor de Árbol**: El profesor crea el Nivel 1, lo expande, añade un set de preguntas, pulsa "+ agregar conexión" y crea el Nivel 2.
2. **Emparejamiento Aleatorio**: Al crear un Torneo por Parejas, el sistema verifica el número de estudiantes de la clase y devuelve pares únicos, manejando correctamente si hay un alumno impar (ej. equipo de 3 o juega solo con multiplicador).
3. **Cambio de Rankings**: Entrar a la pestaña de estudiantes y confirmar que al cambiar entre "XP" y "Niveles", la lista se reordena correctamente de mayor a menor.
