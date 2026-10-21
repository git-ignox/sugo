# [[to do]]

# Sugo Math Refactor Plan → Layered MVC (Firebase-Ready)

Refactor the existing monolithic/scattered structure into a clean 3-layer MVC architecture to improve maintainability and prepare for Firebase integration.

## Critical Bugs (Fix Before Refactor)

### Fatal
- **`modelos/error_matematico.dart:1`**
  Circular self-import. Remove the import line.

### High
- **`main.dart:555`**
  Empty `try/catch {}` block suppresses real exceptions. Replace with proper error handling and logging.
- **`perfil_usuario.dart (toJson)`**
  Mixed language keys (`fullName` vs `edad`) will break Firebase integration. Standardize all keys to Spanish (e.g., `nombreCompleto`).

### Medium
- **`perfil_usuario.dart:61`**
  `racha` defined as `int?` but never null. Convert to non-nullable `int`.
- **`PerfilUsuario`**
  Legacy fields `nivelMaximoDesbloqueado` and `progresoUsuario` duplicate `nivelesMaximosPorCurso`. Remove dead code.

---

## Architecture: 3-Layer MVC

```mermaid
graph TD
    V[Vista Layer<br>UI Only] --> C[Controlador Layer<br>Business Logic]
    C --> R[Repositorio Layer<br>Abstract Data Access]
    R --> RL[Local Impl<br>SharedPreferences/JSON]
    R --> RF[Firebase Impl<br>Firestore]
    
    classDef ui fill:#4CAF50,stroke:#388E3C,stroke-width:2px,color:white;
    classDef logic fill:#2196F3,stroke:#1976D2,stroke-width:2px,color:white;
    classDef data fill:#FF9800,stroke:#F57C00,stroke-width:2px,color:white;
    
    class V ui;
    class C logic;
    class R,RL,RF data;
```

### 1. Model Layer (Data + Persistence)
```plaintext
lib/modelo/
├── entidades/
│   ├── perfil_usuario.dart
│   ├── ejercicio.dart
│   └── habilidad.dart
└── repositorios/
    ├── repositorio_perfil.dart
    ├── repositorio_ejercicios.dart
    ├── impl_local/
    │   ├── perfil_local.dart
    │   └── ejercicios_json.dart
    └── impl_firebase/
        ├── perfil_firestore.dart
        └── ejercicios_firestore.dart
```

### 2. Controller Layer (Business Logic)
```plaintext
lib/controlador/
├── controlador_mapa.dart
├── controlador_leccion.dart
├── controlador_perfil.dart
└── controlador_progreso.dart
```

### 3. View Layer (UI Only)
```plaintext
lib/vista/
├── mapa/
├── leccion/
├── perfil/
└── inicio/
```

### Other
```plaintext
lib/servicios/
lib/widgets/
```

---

## Key Pattern: Swap Local <-> Firebase in One Line

```dart
class ControladorPerfil {
  final RepositorioPerfil _repo = PerfilLocal();

  // Switch to Firebase:
  // final RepositorioPerfil _repo = PerfilFirestore();

  Future<PerfilUsuario?> cargarPerfil() => _repo.cargar();
  Future<void> guardarProgreso(...) => _repo.guardarProgreso(...);
}
```

> **Warning**
> Views must never import `SharedPreferences`, `Firestore`, or `ServicioPerfilUsuario`. They only interact with controllers.

---

## Static Data Migration to JSON

**Current File** -> **Replacement**
- `datos_ejercicios.dart` -> `assets/data/suma.json`
- `datos_resta.dart` -> `assets/data/resta.json`
- `datos_multiplicacion.dart` -> `assets/data/multiplicacion.json`
- `datos_division.dart` -> `assets/data/division.json`

> **Note**: Original `.dart` files are deleted only after JSON validation.

---

## Refactor Phases

### Phase 1: Critical Bug Fixes
- [x] 1 - 2026-03-23
Fix blocking issues in the current codebase to ensure stability before refactoring. Includes removing circular imports, fixing empty try/catch blocks, standardizing JSON keys, correcting nullability (`racha`), and deleting legacy dead fields.

### Phase 2: MVC Architecture Implementation
- [x] 2 - 2026-03-23
Restructure the project into a clean 3-layer architecture (Modelo, Controlador, Vista). Introduce repository interfaces, move business logic into controllers, isolate UI in views, and reduce `main.dart` to a minimal entry point.

#### New Files
**`repositorio_perfil.dart`**
```dart
abstract class RepositorioPerfil {
  Future<PerfilUsuario?> cargar();
  Future<bool> guardar(PerfilUsuario perfil);
  Future<bool> actualizarProgreso({
    required int nivelMaximo,
    required String curso,
  });
  Future<bool> existeUsuario();
}
```

**`repositorio_ejercicios.dart`**
```dart
abstract class RepositorioEjercicios {
  Future<List<Ejercicio>> obtenerLeccion(int numero, String curso);
}
```

**Firebase Stub**
```dart
class PerfilFirestore implements RepositorioPerfil {
  @override
  Future<PerfilUsuario?> cargar() => throw UnimplementedError();
}
```

### Phase 3: Data Migration to JSON
- [x] 3 - 2026-03-23
Replace hardcoded exercise data (`datos_*.dart`) with JSON files in `assets/data/`. Implement a repository to load exercises from assets and keep old data temporarily as fallback until validated.

### Phase 4: Cleanup and Dead Code Removal
- [x] 4 - 2026-03-23
Delete unused files, temporary folders, and legacy data sources after confirming JSON works correctly. Removes technical debt and simplifies the codebase.

**Delete Targets:**
- `generate_path.dart`, `generate_path2.dart`, `generate_path3.dart`, `generate_path4.dart`
- Folders: `Sin nombre/`, `Sin nombre 1/`
- Files: `Sin título.*`
- Data files (after validation): `datos_ejercicios.dart`, etc.

### Phase 5: Testing and Validation
- [x] 5 - 2026-03-23
Add automated tests for controllers and repositories, and perform manual QA. Ensures data persistence, correct exercise loading, and overall app stability before future integrations like Firebase.

#### Verification Commands
```bash
flutter test test/controlador_perfil_test.dart
flutter test test/repositorio_ejercicios_test.dart
```