## [[22-03-2026]]
# [[to do]]

# Infomatrix Technical Session Notes

Sugo Math currently has several **critical structural, security, and architectural issues** that directly impact evaluation and scalability.

## Critical Issues

### Security & API
- **API keys exposed in APK** [[better ai]]
    - Hardcoded in `servicio_ia.dart`.
    - Violates security standards and AI provider ToS.
    - Existing user-key system is ignored.

### Logic
- **Broken AI logic (fractions)** [[better ai]]
    - `resultadoEsperado` is always `1`.
    - AI feedback becomes meaningless.
- **Hardcoded session feedback** [[looks & thoughts]]
    - Always `"Excellent work"` even with 0% score.
- **Inconsistent exam system** [[better exams]]
    - Exams were “removed” but still active in entry flow.
    - Creates narrative inconsistency in presentation.

## Architecture Issues

- **No formal architecture** (no MVC, BLoC, Provider, etc.) [[better structure]]
- **Large monolithic files:**
    - `main.dart` (~1300 lines)
    - `pantalla_leccion.dart` (~1200 lines)
- **Logic + UI completely mixed.**
- **Code duplication:**
    - `PantallaLeccion` and `PantallaFracciones` share duplicated logic.
- **Static services:**
    - `ServicioPerfilUsuario` tightly coupled to local storage.
    - No dependency injection.

## Data & Persistence Problems

- **Entire system stored in one JSON (SharedPreferences)** [[BACKEND]]
    - No transactions.
    - Risk of corruption.
    - Performance issues (serialize/deserialize constantly).
- **Infinite growth:** Session history has no limit.
- **Fake constants:** `kMaxOperando = 99999` but system clamps to 999.

## Algorithmic Issues

- **Fractions module:** Potential infinite loop in fraction generation. [[re-do fractions]]
- **Timer fixed:** 5 seconds per exercise (not adaptive).
- **Exercise generation:** Generated exercises use `id = -1` (not traceable).

## UI / UX Issues

- Empty loading states (`Scaffold()` blank).
- Graph without X-axis labels (no time reference).
- Arcade tab: Only one game but presented as multiple. [[remake the game]]

## Code Quality Issues

- `print()` in production.
- Mixed language naming (English + Spanish) - Need all spanish, comments in english.
- `copyWith` cannot assign `null`.
- Unused / test files in root.
- Dead or misleading flags (`_esModeloPRO = true`).

---

## How to Fix (Priority Plan)

### 1. Security & Integrity (Immediate)
- Remove API keys from code.
- Use `--dart-define` or user-provided keys.
- Fix AI prompt logic (fractions).

### 2. Real Adaptive System
- Initialize `StudentState` from real profile data.
- Apply cognitive decay to:
    - difficulty
    - review suggestions
- Fix personalized review logic.

### 3. Architecture Refactor
- Introduce structure (Service layer, State management).
- Split large files & remove duplicated logic.

### 4. Data Layer Fix
- Replace single JSON model with modular structure (sessions, errors, skills, progress).
- Prepare for future backend (Firebase-ready structure).

### 5. Algorithm Stability
- Add iteration limits to loops.
- Make time expectations adaptive.
- Ensure generated exercises are traceable.

### 6. UI/UX Improvements
- Proper loading indicators.
- Fix graph labeling.
- Align features with actual functionality.

### 7. Code Quality
- Remove unused files & fix lint warnings.
- Standardize naming language.
- Add basic unit tests.

---

## Overview & Next Steps

The project has a **strong conceptual foundation** (AI + adaptive math learning), but the adaptive system is incomplete, architecture is not scalable, and security issues are critical.

> [!WARNING] 
> Right now, the system **looks advanced**, but internally behaves like a **semi-static app with partial adaptation**.

### Progress so far
- Core app is functional.
- Cognitive concepts are partially implemented.
- UI direction is solid (map, gamification).

### Immediate Next Steps
- Move API keys to secure system.
- Fix fraction AI logic.
- Connect adaptive system to real data.
- Clean repository (critical for judging).
- Write proper README + documentation.
- Add at least 5 unit tests.

### Strategic Insight
With your current development speed:
- Full system (architecture + backend + adaptive engine) can be completed in **4–5 months**.
- Remaining time can be used for more courses (algebra, geometry), multiplayer features, and teacher dashboard.