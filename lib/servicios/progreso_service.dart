import '../core/constantes_app.dart';
import '../modelo/entidades/perfil_usuario.dart';
import '../modelo/datos/datos_ejercicios.dart';

/// Centraliza toda la lógica de progresión y desbloqueos.
/// Consulta [PerfilUsuario.leccionesCompletadas] (Map<int, String>)
/// donde la clave es el número de lección completada.
class ProgresoService {
  // ── SUMA / RESTA ─────────────────────────────────────────────

  static int leccionesCompletadasEnCurso(PerfilUsuario p, String cursoKey) {
    return p.leccionesCompletadasPorCurso[cursoKey]?.length ?? 0;
  }

  /// El Modo Libre de repaso se desbloquea al completar los 50 niveles.
  static bool desbloqueaModoLibre(PerfilUsuario p, String curso) =>
      (p.leccionesCompletadasPorCurso[curso]?.length ?? 0) >= kMaxLeccionesSuma;

  // ── MULTIPLICACIÓN ───────────────────────────────────────────

  /// La tabla activa para una lección: 1-10, 0 = mixto, -1 = avanzado.
  static int tablaActiva(int leccionId) {
    if (leccionId >= kInicioMultAvanzado) return -1;
    if (leccionId >= kInicioMultMixto)    return 0;
    return ((leccionId - 1) ~/ kLeccionesMultPorModulo) + 1;
  }

  /// Primera lección de cada módulo: ejercicios en orden estricto.
  static bool esLeccionOrdenada(int leccionId) =>
      (leccionId - 1) % kLeccionesMultPorModulo == 0;

  /// Se desbloquea el repaso mixto al completar tablas 1-10.
  static bool desbloqueaMultMixto(PerfilUsuario p) =>
      (p.nivelesMaximosPorCurso['Multiplicación'] ?? 1) >= kMaxLeccionesMultBase;

  /// Se desbloquea multiplicación avanzada al completar el mixto.
  static bool desbloqueaMultAvanzado(PerfilUsuario p) =>
      (p.nivelesMaximosPorCurso['Multiplicación'] ?? 1) >= kFinMultMixto;

  // ── DIVISIÓN / FRACCIONES ────────────────────────────────────

  /// Fracciones se desbloquean al completar los 5 módulos de división.
  static bool desbloqueaFracciones(PerfilUsuario p) =>
      (p.nivelesMaximosPorCurso['División'] ?? 1) >= kMaxLeccionesDiv;

  // ── TIPO DE EJERCICIO ────────────────────────────────────────

  /// Distribución automática de tipo de mecánica por número de lección.
  static TipoEjercicio tipoPorLeccion(int leccionId) {
    if (leccionId % 5 == 0) return TipoEjercicio.emparejar;
    if (leccionId % 3 == 0) return TipoEjercicio.opcionMultiple;
    return TipoEjercicio.completar;
  }

  // ── UTILIDADES ───────────────────────────────────────────────

  /// Módulo al que pertenece la lección (1-based).
  static int moduloDeLeccion(int leccionId,
          {int porModulo = kLeccionesPorModulo}) =>
      ((leccionId - 1) ~/ porModulo) + 1;

  /// Número de dígitos objetivo para el módulo de suma/resta (1-5 cifras).
  static int digitosPorModulo(int modulo) => modulo.clamp(1, 5);

  /// Dificultad del Modo Libre adaptada al rendimiento (0-100).
  static int cifrasLibresPorRendimiento(int rendimiento) {
    if (rendimiento > 80) return 5;
    if (rendimiento > 50) return 4;
    return 3;
  }
}

