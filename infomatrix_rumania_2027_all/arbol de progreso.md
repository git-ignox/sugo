# Plan de Implementación: Árbol Isométrico como Mapa Principal

El objetivo es reemplazar completamente el antiguo mapa lineal (Río y onda senoidal) con el nuevo sistema de Nodos Isométricos (Piedras, Excavación y Obeliscos), y asentar las bases para un mapa no lineal con ramas.

## 1. Ajuste del Obelisco de Examen

NOTE

Actualmente, `thickness` está en 25.0 y `maxThickness` en 30.0 (en la demo). Reduciremos el grosor base de las capas del diamante de `25.0` a `15.0` o `18.0` para que el octaedro sea menos tosco y grueso, manteniendo la solidez visual sin huecos.

## 2. Reemplazo del Río en `vista_mapa.dart`

WARNING

Eliminaremos el `PintorCamino` (el río azul) y la generación procedimental mediante `sin()`. En su lugar, migraremos la lógica de renderizado de `arbol_habilidades_demo.dart` (uso de `NodoIsometrico`, `NodoExamen` y `RamasPainter`) directamente a la `VistaMapa`.

**Cambios en el código:**

- El fondo del mapa pasará a ser el fondo oscuro o el fondo animado que acabamos de agregar (ya no el fondo blanco del río).
- Los "Botones de Nodos" 2D antiguos serán reemplazados por los `NodoIsometrico` interactivos.
- Mapearemos el progreso real del usuario (`nivelMaximo` y `leccionesCompletadas`) al estado de los nodos isométricos (`isLocked`, `isCompleted`, `repetitionLevel`).

## 3. Arquitectura para un Mapa No Lineal (Con Ramas)

IMPORTANT

Para responder a tu duda sobre cómo construir un mapa ramificado, la arquitectura que implementaré usará una estructura de **Grafos por Niveles (Filas)**.

### ¿Cómo funcionará la nueva arquitectura que te dejaré preparada?

En lugar de un bucle simple `for (int i=1; i<=500)`, usaremos una estructura de datos basada en **Niveles (Filas)**. Cada fila puede tener 1, 2 o más nodos.

Por ejemplo:

dart

List<List<NodoMapa>> estructuraMapa = [

  // Fila 1 (Nivel 1)

  [ NodoMapa(id: 'L1', esExamen: false) ],

  // Fila 2 (Nivel 2) - ¡Aquí se divide el camino!

  [ 

    NodoMapa(id: 'L2_A', parentId: 'L1', icon: Icons.calculate), 

    NodoMapa(id: 'L2_B', parentId: 'L1', icon: Icons.extension) // Misión secundaria o tema alternativo

  ],

  // Fila 3 (Nivel 3) - El camino se vuelve a unir para un examen

  [ NodoMapa(id: 'Examen1', parentId: 'L2_A', esExamen: true) ],

];

**Ventajas de este sistema:**

1. **Posicionamiento Automático:** El sistema leerá cuántos nodos hay en una fila y los distribuirá horizontalmente de forma equitativa. Si hay 1 nodo, va al centro. Si hay 2, se separan a los lados.
2. **Conexiones Automáticas:** El `RamasPainter` dibujará automáticamente una línea curva que conecta el `parentId` con el nuevo nodo.
3. **Control Total:** Puedes definir misiones secundarias paralelas simplemente agregando un nodo extra en una fila apuntando al mismo padre.

### Generador Procedimental Mixto

Como tienes 500 niveles, escribir 500 filas a mano es agotador. Crearé un **Generador** que construirá la ruta principal de forma automática (1 a 500), pero que incluirá lógica para que cada X niveles (ej. cada múltiplo de 5) se genere una "rama" o "misión secundaria" al lado del nodo principal, para que ya tengas el esqueleto ramificado funcionando.

## Verificación

- Abrir la app y verificar que la Pantalla Principal ahora carga el árbol isométrico conectado al progreso real en Firestore/Local.
- Ver visualmente que los Exámenes son menos gruesos.
- Comprobar el scroll y que el árbol se auto-enfoque en el nivel más alto alcanzado por el usuario.

## User Review Required

¿Estás de acuerdo con utilizar este sistema de **Filas** y un generador automático que cree la línea principal y añada misiones secundarias laterales para darle ese aspecto de "Árbol Ramificado"? Si apruebas el plan, comienzo a inyectar todo este código en tu mapa principal.


# Correcciones de Niveles y Desbloqueos en el Mapa

Este plan detalla los cambios para:

1. Hacer los niveles comunes más coloridos simulando bloques de Minecraft (piso de piedra, medio de tierra/marrón y tope de pasto/verde).
2. Corregir el error de desbloqueo de la lección 2 para que se desbloqueen sus dos hijos (3 y 4) y no solo el 3, cambiando la lógica de desbloqueo lineal a una basada en el grafo de dependencias de la lección.
3. Permitir configurar colores personalizados para nodos específicos definiendo un parámetro `coloresTema` (que acepte 1 o 3 colores) en cada nodo.

## Proposed Changes

### Componente de UI (Nodos)

#### [MODIFY] nodo_isometrico.dart

- Agregar el parámetro `List<Color>? coloresTema` a `NodoIsometrico`.
- Si `coloresTema` tiene 3 colores: se usarán como Base, Media y Superior respectivamente.
- Si `coloresTema` tiene 1 color: se usará como color Superior y se calcularán automáticamente los colores Base y Medio oscureciendo este color (usando una función helper similar a `_darken`).
- Si `coloresTema` es null, se usarán los colores por defecto:
    - Base: `Color(0xFF78909C)` (Gris piedra)
    - Capa Media: `Color(0xFF8D6E63)` (Marrón tierra)
    - Capa Superior: `Color(0xFF4CAF50)` (Verde pasto) para niveles desbloqueados/completados.
    - Para niveles bloqueados se usarán tonos oscuros/grisáceos coherentes.

---

### Componente de Datos (Progreso y Repositorio)

#### [MODIFY] repositorio_perfil.dart

- Actualizar `actualizarProgreso` para que acepte la lista de lecciones completadas: `List<int>? leccionesCompletadas`.

#### [MODIFY] perfil_local.dart

- Implementar la recepción y guardado de `leccionesCompletadas` en `actualizarProgreso`.

#### [MODIFY] perfil_firestore.dart

- Guardar de forma atómica la lista de lecciones completadas del curso en Firestore para mantener la consistencia en la nube:
    
    dart
    
    updateData['leccionesCompletadasPorCurso.$curso'] = leccionesCompletadas;
    

#### [MODIFY] controlador_perfil.dart

- Pasar `leccionesCompletadas.keys.toList()` al llamar a `_repo.actualizarProgreso`.

---

### Vista del Mapa (Lógica de Desbloqueo por Grafo)

#### [MODIFY] vista_mapa.dart

- Modificar `DefinicionNodo` para incluir `final List<Color>? coloresTema;`.
- Implementar un método helper `bool _estaNodoDesbloqueado(DefinicionNodo nodo)` que verifica:
    - Si el nodo no tiene padre (`parentId == null`), está desbloqueado por defecto.
    - Si el nodo tiene padre, busca el nodo padre y verifica si el `numeroLeccion` del padre está en `leccionesCompletadas`.
- En `_construirNodosVisuales`:
    - Pasar el campo `nodo.coloresTema` al instanciar `NodoIsometrico`.
    - Determinar `isLocked` mediante `!_estaNodoDesbloqueado(nodo)` en lugar de comparar contra `nivelMaximo`.
- En `_iniciarNivel`:
    - Determinar `bloqueado` con `!_estaNodoDesbloqueado(nodoAsociado)` en vez de `numeroNivel > nivelMaximo`.

## Verification Plan

### Manual Verification

- Cargar la pantalla del mapa y verificar visualmente que los nodos normales luzcan como bloques de piedra, tierra y pasto.
- Probar definiendo colores personalizados (1 y 3 colores) para algún nodo en `_cargarCursoDemo()` y confirmar que se renderizan adecuadamente.
- Completar la lección 2 y confirmar que tanto la lección 3 (3A) como la lección 4 (3B) se muestran desbloqueadas e interactivas.
# Walkthrough - Ajustes de Niveles y Desbloqueos en el Mapa

Hemos corregido con éxito la visualización de los niveles del mapa y la lógica de desbloqueo para rutas ramificadas.

## Cambios Realizados

### 1. Visualización de Niveles Temáticos

- **Diseño de Bloques**: Modificamos nodo_isometrico.dart para que por defecto los nodos del mapa tengan un aspecto colorido simulando bloques compuestos por:
    - Capa Base: Piedra (Gris)
    - Capa Media: Tierra/Marrón
    - Capa Superior: Pasto/Verde
- **Soporte para Colores de Tema Personalizados**:
    - Tanto NodoIsometrico como NodoExamen ahora reciben un parámetro opcional `coloresTema` (lista de 1 o 3 colores).
    - Si se proporciona 1 color, se calcula automáticamente un degradado de 3 capas oscureciendo el color principal. Si se proporcionan 3, se asignan directamente a cada una de las capas.
    - Para los nodos bloqueados, se desaturan y oscurecen estos colores de forma dinámica con un helper `_muteColor`.
    - Añadimos ejemplos de uso de colores personalizados en el mapa demo (`_cargarCursoDemo()` de vista_mapa.dart) en los niveles 8 (tema morado) y 9 (tema rosa/fucsia).

### 2. Corrección del Desbloqueo de Lección 2 (Estructura de Grafo/Ramificaciones)

- **Causa del Problema**: Anteriormente, el desbloqueo y dibujo de estados (`isLocked`) se calculaba de forma lineal haciendo `numeroLeccion > nivelMaximo`. Al tener ramificaciones en el mapa (como 3A y 3B que heredan de 2), esto causaba que al completar la lección 2 (`nivelMaximo` incrementado a 3), solo se desbloqueara la 3A (número 3) pero no la 3B (número 4).
- **Solución Aplicada**:
    - Modificamos vista_mapa.dart para implementar la lógica de desbloqueo por dependencias usando el helper `_estaNodoDesbloqueado(DefinicionNodo nodo)`. Un nodo se desbloquea si no tiene padre (`parentId == null`) o si el nodo padre está en la lista de lecciones completadas del perfil (`leccionesCompletadas`).
    - Actualizamos las interfaces del repositorio local y de Firebase repositorio_perfil.dart, perfil_local.dart y perfil_firestore.dart para sincronizar de forma atómica la lista completa de lecciones completadas (`leccionesCompletadasPorCurso`) en la base de datos cada vez que se guarda progreso, asegurando consistencia de datos entre ejecuciones y dispositivos.

## Verificación

- Se ejecutó `flutter analyze` confirmando que no existen errores sintácticos o de compilación en los archivos modificados.