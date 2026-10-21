import 'dart:math';
import '../modelo/datos/datos_ejercicios.dart';
import '../modelo/entidades/perfil_usuario.dart';
import '../modelo/entidades/error_matematico.dart';
import 'motor_cognitivo.dart';
import 'progreso_service.dart';
import 'generador_matematico.dart';
import '../modelo/repositorios/impl_local/ejercicios_json.dart';

// SERVICIO: GENERACIÓN INTELIGENTE DE EJERCICIOS
class GeneradorEjercicios {
  static final _random = Random();

  static Future<List<EjercicioModelo>> obtenerEjerciciosParaLeccion({
    required int numeroLeccion,
    required String curso,
    required PerfilUsuario perfil,
    int cantidad = 10,
    bool esModoExamen = false,
    bool modoLibre = false,
    int rendimiento = 50, // 0-100, para Modo Libre adaptativo
  }) async {
    // ── MODO LIBRE (Suma / Resta) ───────────────────────────
    if (modoLibre) {
      final op = curso == 'Resta' ? OperacionMath.resta : OperacionMath.suma;
      return List.generate(
        cantidad,
        (_) => GeneradorMatematico.generarSumaRestaLibre(op,
            rendimiento: rendimiento),
      );
    }

    // ── REPOSITORIO POR CURSO ────────────────────────────────
    final jsonRepo = EjerciciosJson();
    Map<int, List<EjercicioModelo>> repositorio = await jsonRepo.obtenerCursoCompleto(curso);
    OperacionMath operacion;

    switch (curso) {
      case 'Resta':
        operacion = OperacionMath.resta;
        break;
      case 'Multiplicación':
        operacion = OperacionMath.multiplicacion;
        break;
      case 'División':
        operacion = OperacionMath.division;
        break;
      case 'Fracciones':
        operacion = OperacionMath.fraccion;
        break;
      default:
        operacion = OperacionMath.suma;
    }

    // ── MULTIPLICACIÓN: lección ordenada vs. aleatoria ──────
    if (curso == 'Multiplicación' &&
        ProgresoService.esLeccionOrdenada(numeroLeccion)) {
      final repo = repositorio[numeroLeccion] ?? repositorio[1] ?? [];
      final ordered = List<EjercicioModelo>.from(repo);
      
      final result = <EjercicioModelo>[];
      for (int i = 0; i < cantidad && i < ordered.length; i++) {
        result.add(ordered[i]);
      }
      // Completar si hay menos elementos que los pedidos
      while (result.length < cantidad && ordered.isNotEmpty) {
        result.add(ordered[_random.nextInt(ordered.length)]);
      }
      return result.isEmpty ? [const EjercicioModelo(id: 0, a: 1, b: 1, resultado: 1, operacion: 'x')] : result;
    }

    // ── SELECCIÓN BASE ───────────────────────────────────────
    List<EjercicioModelo> base = List.from(repositorio[numeroLeccion] ?? []);

    if (curso == 'Suma') {
      base = base.map((e) {
        int a = e.a;
        int b = e.b;
        while (a + b > 999 || a > 999 || b > 999) {
          a = max(1, a ~/ 2);
          b = max(1, b ~/ 2);
        }
        if (a != e.a || b != e.b) {
          return e.copyWith(a: a, b: b, resultado: a + b);
        }
        return e;
      }).toList();
    }

    if (base.isEmpty) {
      return [const EjercicioModelo(id: 0, a: 1, b: 1, resultado: 2)];
    }

    // ── ADAPTACIÓN COGNITIVA ─────────────────────────────────
    bool necesitaRepaso = perfil.habilidades.any((h) =>
        h.id.contains(curso.toLowerCase()) &&
        MotorCognitivo.calcularDecaimiento(h) < 0.6);

    if (necesitaRepaso && numeroLeccion > 1) {
      final repaso = List<EjercicioModelo>.from(
          repositorio[numeroLeccion - 1] ?? []);
      if (repaso.isNotEmpty) {
        base.shuffle(_random);
        repaso.shuffle(_random);
        final n = cantidad - 2;
        if (base.length > n) base = base.sublist(0, n);
        base.addAll(repaso.take(2));
      }
    }

    // ── EXAMEN MIXTO (fácil / medio / difícil) ───────────────
    if (esModoExamen) {
      return _generarExamenMixto(
          repositorio: repositorio,
          leccionId: numeroLeccion,
          cantidad: cantidad,
          operacion: operacion,
      );
    }

    // ── ASIGNAR TIPO POR LECCIÓN ─────────────────────────────
    base.shuffle(_random);
    if (base.length > cantidad) base = base.sublist(0, cantidad);

    final tipo = ProgresoService.tipoPorLeccion(numeroLeccion);
    return base.map((e) => e.copyWith(tipo: tipo)).toList();
  }

  // ── EXAMEN: mezcla difícil/media/fácil y varios tipos ─────
  static List<EjercicioModelo> _generarExamenMixto({
    required Map<int, List<EjercicioModelo>> repositorio,
    required int leccionId,
    required int cantidad,
    required OperacionMath operacion,
  }) {
    final examen = <EjercicioModelo>[];

    final facil = leccionId > 2
        ? List<EjercicioModelo>.from(repositorio[leccionId - 2] ?? [])
        : <EjercicioModelo>[];

    final medio = leccionId > 1
        ? List<EjercicioModelo>.from(repositorio[leccionId - 1] ?? [])
        : <EjercicioModelo>[];

    final dificil = List<EjercicioModelo>.from(repositorio[leccionId] ?? []);

    facil.shuffle(_random);
    medio.shuffle(_random);
    dificil.shuffle(_random);

    final nFacil = (cantidad * 0.25).round();
    final nMedio = (cantidad * 0.35).round();
    final nDificil = cantidad - nFacil - nMedio;

    examen.addAll(facil.take(nFacil)
        .map((e) => e.copyWith(tipo: TipoEjercicio.opcionMultiple)));
    examen.addAll(medio.take(nMedio)
        .map((e) => e.copyWith(tipo: TipoEjercicio.completar)));
    examen.addAll(dificil.take(nDificil)
        .map((e) => e.copyWith(tipo: TipoEjercicio.emparejar)));

    while (examen.length < cantidad && dificil.isNotEmpty) {
      examen.add(dificil[_random.nextInt(dificil.length)]
          .copyWith(tipo: TipoEjercicio.completar));
    }

    examen.shuffle(_random);
    return examen.take(cantidad).toList();
  }

  // ── EXAMEN DE NIVEL (por curso) ─────────────────────
  static Future<List<EjercicioModelo>> obtenerEjerciciosExamen(String curso, {int cantidad = 15}) async {
    final examen = <EjercicioModelo>[];

    final jsonRepo = EjerciciosJson();
    final repo = await jsonRepo.obtenerCursoCompleto(curso);
    String op;
    
    switch (curso) {
      case 'Resta': op = '-'; break;
      case 'Multiplicación': op = '×'; break;
      case 'División': op = '÷'; break;
      case 'Fracciones': op = '/'; break;
      case 'Suma':
      default: op = '+'; break;
    }

    final pool = <EjercicioModelo>[];

    for (int leccion = 1; leccion <= 50; leccion++) {
      if (repo.containsKey(leccion)) {
        pool.addAll(repo[leccion]!.map((e) {
          if (curso == 'Suma') {
            int a = e.a;
            int b = e.b;
            while (a + b > 999 || a > 999 || b > 999) {
              a = max(1, a ~/ 2);
              b = max(1, b ~/ 2);
            }
            return e.copyWith(
              a: a,
              b: b,
              resultado: a + b,
              operacion: op,
              tipo: _random.nextBool()
                  ? TipoEjercicio.completar
                  : TipoEjercicio.opcionMultiple,
            );
          } else {
            return e.copyWith(
              operacion: op,
              tipo: _random.nextBool()
                  ? TipoEjercicio.completar
                  : TipoEjercicio.opcionMultiple,
            );
          }
        }));
      }
    }

    if (pool.isNotEmpty) {
      pool.shuffle(_random);
      examen.addAll(pool.take(cantidad));
    }

    return examen;
  }

  // ── LECCIONES DE REPASO (BASED ON ERRORS) ─────────────────────
  static Future<List<EjercicioModelo>> obtenerEjerciciosRepaso({
    required PerfilUsuario perfil,
    int cantidad = 10,
  }) async {
    if (perfil.erroresHistorial.isEmpty) {
      return await obtenerEjerciciosExamen('Suma', cantidad: cantidad);
    }

    final list = <EjercicioModelo>[];
    final errores = List<ErrorMatematico>.from(perfil.erroresHistorial);
    errores.sort((a, b) => b.fecha.compareTo(a.fecha)); 

    for (var error in errores.take(cantidad)) {
      list.add(EjercicioModelo(
        id: -1,
        a: error.a,
        b: error.b,
        resultado: error.resultadoEsperado,
        operacion: error.operacion,
        tipo: _random.nextBool() ? TipoEjercicio.completar : TipoEjercicio.opcionMultiple,
      ));
    }

    while (list.length < cantidad) {
       final fallback = (await obtenerEjerciciosExamen('Suma', cantidad: 1)).first;
       list.add(fallback);
    }
    
    list.shuffle(_random);
    return list;
  }
}
