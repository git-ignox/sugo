# [[to do]]

# Sugo Math — Backend Strategy

## Global Events

### Tormenta de Sumas
- **Description:** Evento global de 24 horas donde todos los ejercicios de suma otorgan el doble de puntos.
- **Trigger:** Se activa desde un documento de administrador en Firestore.
- **Visuals:** Suki aparece con paraguas en el mapa global.

### El Puente Caído
- **Description:** Un evento de bloqueo global que detiene el progreso en el mapa.
- **Trigger:** Se desbloquea únicamente cuando la comunidad alcanza un número total de ejercicios correctos.
- **Visuals:** Incluye barra de progreso colectiva visible en tiempo real.

### Modo Niebla
- **Description:** Evento temporal de una hora.
- **Mechanic:** Los ejercicios muestran números con un dígito oculto.
- **Visuals:** Cambio visual completo del mapa a modo oscuro con niebla.

---

## Peer-Triggered Events

```mermaid
graph LR
    A[Alumno A] -- Reta --> B[Alumno B]
    B -- Gana --> A_Pierde[A Pierde Puntos]
    B -- Pierde --> A_Gana[A Gana Puntos]
```

### Desafío Lanzado
Un alumno reta directamente a otro dentro del aula. El retado recibe una notificación de Suki.
- **Si gana el retado:** el retador pierde puntos
- **Si pierde el retado:** el retador gana puntos

### Racha Contagiosa
Cuando un alumno alcanza una racha de 7 días consecutivos, se envía una notificación a todo el aula incentivando competencia social.

### Cadena de Respuestas
Un alumno resuelve un ejercicio y lo pasa a otro. La cadena continúa entre estudiantes.
- Si alguien falla: Se rompe la cadena y se expone quién la rompió.

---

## Aula (Automático)

### Hora de Oro
Se activa automáticamente cuando el **70% del aula** está conectada simultáneamente. Aplica multiplicador de puntos en tiempo real y Suki realiza una animación especial.

### Alumno Fantasma
Si un alumno no entra en 3 días, aparece un fantasma de Suki en su posición dentro del mapa del aula. Otros alumnos pueden enviar una “invocación” (notificación push).

---

## Arquitectura (Decisiones Confirmadas)

```mermaid
flowchart TD
    Client[App Cliente] -->|HTTPS / App Check| CF[Cloud Functions Proxy]
    CF -->|Secure API Key| IA[IA Provider]
    
    Client -->|Realtime / Firestore| DB[(Firebase Data)]
    
    subgraph Security
        AppCheck[Firebase App Check]
    end
```

### Eliminación de Perfil Local
Todo el sistema de usuario se centraliza en Firestore. No se mantiene estado local persistente.

### Proxy de IA con Cloud Functions
El servicio de IA se mueve completamente a backend. Las API keys dejan de existir en el cliente.

### Firebase App Check
Protección obligatoria contra abuso de bots. Clave para mantener el plan gratuito operativo.

---

## Aula en Tiempo Real (Core)

- **Classroom Room Codes:** Sistema de ingreso por código único de aula. Colección en Firestore con relaciones profesor -> alumnos.
- **Live Leaderboard:** Ranking en tiempo real por aula usando Realtime Database. Actualización instantánea.
- **Math Duels 1v1:** Salas efímeras donde dos alumnos compiten con el mismo set de ejercicios. Sincronización vía Realtime DB.

---

## Eventos Dinámicos del Aula (Alta Prioridad)

- **Interruptor Global del Profesor:** El profesor activa eventos en tiempo real con un simple booleano en Realtime DB.
- **Tormenta de Multiplicación (Aula):** Multiplicador aplicado a operaciones definidas por el profesor en un aula específica.
- **Ventana de Bonus Coordinado:** Evento breve donde todos deben responder dentro de una ventana de tiempo.
- **Bloqueo Colaborativo:** El mapa del aula se bloquea. Requiere respuestas correctas colectivas para desbloquear.
- **Evento de Dominio:** Detecta si el aula falla en un tipo de ejercicio y lanza un evento enfocado en esa debilidad.

---

## Configuración Dinámica

- **Remote Config — Dificultad:** Control total sobre `kMaxOperando` desde la nube.
- **Feature Flags:** Activación progresiva de módulos como división o fracciones.
- **Anti-frustración:** Variable configurable que detecta fallos consecutivos y dispara intervención de Suki.

---

## Usuarios

- **Anonymous -> Cuenta Persistente:** Inicia sin cuenta. Tras progresar, se solicita vincular.
- **Rol de Profesor:** Separación completa. Vista agregada del aula y control de eventos.

---

## Notas de Diseño
- Los eventos son el **núcleo de retención**, no el contenido.
- El aula debe sentirse viva incluso sin intervención del profesor.
- La sincronización en tiempo real es más importante que la complejidad visual.
- Priorizar siempre **mecánicas colectivas** sobre individuales.
- Todo debe poder activarse desde la nube sin deploy.

---

## Priorización (Impacto vs Esfuerzo)

### Núcleo Crítico (Alto Impacto, Bajo Esfuerzo)
- Proxy de IA con Cloud Functions (Bloqueo Técnico)
- Firebase App Check
- Persistencia del Perfil Cognitivo
- Weakness Collections (`debilidades`)
- Classroom Room Codes

### Multiplicadores de Valor (Alto Impacto, Medio Esfuerzo)
- Live Leaderboard por Aula
- Math Duels 1v1
- Classroom World Events
- Adaptive Timer Calibration

### Inteligencia Real (Alto Impacto, Alto Esfuerzo)
- Decay Persistence (Ciencia cognitiva, simulando memoria humana)
- A/B Testing de modelos cognitivos

### Infraestructura de Control (Medio Impacto, Bajo Esfuerzo)
- Remote Config — `kMaxOperando`
- Feature Flags
- Anti-frustración configurable

### Observabilidad
- Crashlytics con `node_id`
- Performance Monitoring en Generador

### Postergar
- Inyección de repositorio vía Remote Config
- Node Culling con Firestore
- Anonymous -> Permanent Auth
- Profesor como rol separado

---

## Orden de Ejecución Recomendado

1. **Fase 1 — Blindaje + Base:** Proxy IA, App Check, Persistencia Perfil, Debilidades.
2. **Fase 2 — Social Core:** Room Codes, Live Leaderboard, World Events.
3. **Fase 3 — Engagement:** Math Duels, Adaptive Timer.
4. **Fase 4 — Optimización:** Remote Config, Feature Flags, Anti-frustración.
5. **Fase 5 — Ciencia Real:** Decay Persistence, A/B Testing.