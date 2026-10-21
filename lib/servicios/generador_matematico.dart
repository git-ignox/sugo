import 'dart:math';
import '../modelo/datos/datos_ejercicios.dart';
import '../core/constantes_app.dart';
import 'progreso_service.dart';
import '../modelo/repositorios/impl_local/datos_estaticos.dart';
import '../modelo/repositorios/impl_firebase/debilidades_firestore.dart';

enum OperacionMath { suma, resta, multiplicacion, division, fraccion }

enum TipoIncognita { a, b, resultado, operacion }

// ── PROBLEMA: múltiples opciones numéricas ───────────────────
class ProblemaGenerado {
  final EjercicioModelo ejercicio;
  final OperacionMath operacion;
  final List<int> opciones;

  ProblemaGenerado({
    required this.ejercicio,
    required this.operacion,
    required this.opciones,
  });
}

// ── PROBLEMA: dos piedras (agarre doble) ─────────────────────
class ProblemaDosPiedras {
  final EjercicioModelo ejercicio;
  final OperacionMath operacion;
  final String objetivo;
  final String simboloOperacion;
  final List<int> opciones;

  ProblemaDosPiedras({
    required this.ejercicio,
    required this.operacion,
    required this.objetivo,
    required this.simboloOperacion,
    required this.opciones,
  });
}

// ── PROBLEMA: hueco en la ecuación ───────────────────────────
class ProblemaHueco {
  final EjercicioModelo ejercicio;
  final OperacionMath operacion;
  final TipoIncognita incognita;
  final List<String> opciones;
  final String respuestaCorrecta;

  ProblemaHueco({
    required this.ejercicio,
    required this.operacion,
    required this.incognita,
    required this.opciones,
    required this.respuestaCorrecta,
  });

  String get simboloOperacion =>
      GeneradorMatematico.simboloOperacion(operacion);
}

// ── PROBLEMA: Fracciones (Numerador / Denominador) ───────────
class ProblemaFraccion {
  final EjercicioModelo ejercicio;
  final String tipoLeccion; // 'basico', 'equivalentes', 'comparar', 'suma'
  final List<String> opciones; // Usado para opciones múltiples si se requiere
  final String respuestaCorrecta;
  
  // Para comparar fracciones:
  final int? a2; 
  final int? b2;

  ProblemaFraccion({
    required this.ejercicio,
    required this.tipoLeccion,
    this.opciones = const [],
    this.respuestaCorrecta = '',
    this.a2,
    this.b2,
  });
}

// ── PROBLEMA: emparejar (dos columnas de tarjetas) ───────────
class ProblemaEmparejar {
  final List<String> expresiones; // columna izquierda
  final List<String> resultados;  // columna derecha (mezclados)

  ProblemaEmparejar({
    required this.expresiones,
    required this.resultados,
  });
}

// ─────────────────────────────────────────────────────────────
class GeneradorMatematico {
  static final _random = Random();

  // ── HELPER: rango aleatorio por número de cifras ──────────
  static int _rangoAleatorio(int cifras) {
    final min = _pow10(cifras - 1);
    final max = _pow10(cifras) - 1;
    return min + _random.nextInt(max - min + 1);
  }

  static int _pow10(int n) {
    int result = 1;
    for (int i = 0; i < n; i++) {
      result *= 10;
    }
    return result;
  }

  // ── REPOSITORIO BASE ──────────────────────────────────────
  static EjercicioModelo _obtenerEjercicioBase(
      OperacionMath operacion, int leccionId) {
    List<EjercicioModelo>? repo;

    switch (operacion) {
      case OperacionMath.suma:
        repo = DatosEstaticos.suma[leccionId];
        break;
      case OperacionMath.resta:
        repo = DatosEstaticos.resta[leccionId];
        break;
      case OperacionMath.multiplicacion:
        repo = DatosEstaticos.multiplicacion[leccionId];
        break;
      case OperacionMath.division:
        repo = DatosEstaticos.division[leccionId];
        break;
      case OperacionMath.fraccion:
        repo = DatosEstaticos.fracciones[leccionId];
        break;
    }

    repo ??= DatosEstaticos.suma[1]!;
    EjercicioModelo e = repo[_random.nextInt(repo.length)];

    if (operacion == OperacionMath.suma) {
      int a = e.a;
      int b = e.b;
      while (a + b > 999 || a > 999 || b > 999) {
        a = max(1, a ~/ 2);
        b = max(1, b ~/ 2);
      }
      if (a != e.a || b != e.b) {
        return e.copyWith(a: a, b: b, resultado: a + b);
      }
    }

    return e;
  }

  // ── REPOSITORIO CON ORDEN (para 1ª lección de módulo mult) ──
  static EjercicioModelo _obtenerEjercicioOrdenado(
      OperacionMath operacion, int leccionId, int indice) {
    final repo = DatosEstaticos.multiplicacion[leccionId] ?? DatosEstaticos.suma[1]!;
    return repo[indice % repo.length];
  }

  // ── INCÓGNITA PARA MULTIPLICACIÓN (varía con el módulo) ──
  static TipoIncognita _incognitaMultiplicacion(int modulo) {
    if (modulo <= 1) return TipoIncognita.resultado;
    final r = _random.nextInt(10);
    if (r < 4) return TipoIncognita.resultado;
    if (r < 7) return TipoIncognita.a;
    return TipoIncognita.b;
  }

  // ── MODO LIBRE ADAPTATIVO (Suma / Resta) ─────────────────
  static EjercicioModelo generarSumaRestaLibre(
      OperacionMath op, {int rendimiento = 50}) {
    assert(op == OperacionMath.suma || op == OperacionMath.resta);
    int maxCifras = ProgresoService.cifrasLibresPorRendimiento(rendimiento);
    
    if (op == OperacionMath.suma && maxCifras > 3) {
      maxCifras = 3;
    }

    int cifrasA = _random.nextInt(max(1, maxCifras - 2)) + min(3, maxCifras);
    int cifrasB = _random.nextInt(max(1, maxCifras - 2)) + min(3, maxCifras);
    
    int a = _rangoAleatorio(cifrasA);
    int b = _rangoAleatorio(cifrasB);
    
    if (op == OperacionMath.suma) {
      while (a + b > 999) {
        a = max(1, a ~/ 2);
        b = max(1, b ~/ 2);
      }
    }

    assert(a <= kMaxOperando && b <= kMaxOperando);
    if (op == OperacionMath.resta && b > a) {
      final t = a;
      a = b;
      b = t;
    }
    final resultado = op == OperacionMath.suma ? a + b : a - b;
    return EjercicioModelo(id: -1, a: a, b: b, resultado: resultado);
  }

  // ── PROBLEMA CLÁSICO (Mecánicas 1 y 2) ───────────────────
  static ProblemaGenerado generarProblema({
    required OperacionMath operacion,
    required int leccionId,
    int numOpciones = 4,
    int indiceOrdenado = 0,
  }) {
    final EjercicioModelo ejercicio;
    if (operacion == OperacionMath.multiplicacion &&
        ProgresoService.esLeccionOrdenada(leccionId)) {
      ejercicio = _obtenerEjercicioOrdenado(operacion, leccionId, indiceOrdenado);
    } else {
      ejercicio = _obtenerEjercicioBase(operacion, leccionId);
    }

    final List<int> opciones = [ejercicio.resultado];
    while (opciones.length < numOpciones) {
      final variacion = _random.nextInt(10) + 1;
      final bool sumar = _random.nextBool();
      int trampa = sumar
          ? ejercicio.resultado + variacion
          : ejercicio.resultado - variacion;
      if (trampa < 0 && ejercicio.resultado >= 0) {
        trampa = ejercicio.resultado + variacion;
      }
      if (!opciones.contains(trampa)) opciones.add(trampa);
    }
    opciones.shuffle(_random);

    return ProblemaGenerado(
      ejercicio: ejercicio,
      operacion: operacion,
      opciones: opciones,
    );
  }

  /// Genera un problema tipo "agarre doble" donde el jugador elige a y b.
  static ProblemaDosPiedras generarProblemaDosPiedras({
    required OperacionMath operacion,
    required int leccionId,
    int numOpciones = 4,
  }) {
    final ejercicio = _obtenerEjercicioBase(operacion, leccionId);
    final List<int> opciones = [ejercicio.a, ejercicio.b];

    while (opciones.length < numOpciones) {
      final baseAleatoria = _random.nextBool() ? ejercicio.a : ejercicio.b;
      final variacion = _random.nextInt(5) + 1;
      int trampa = _random.nextBool()
          ? baseAleatoria + variacion
          : baseAleatoria - variacion;
      if (trampa < 0) trampa = baseAleatoria + variacion;

      bool esMala = false;
      if (operacion == OperacionMath.suma &&
          (trampa + ejercicio.a == ejercicio.resultado ||
              trampa + ejercicio.b == ejercicio.resultado)) {
        esMala = true;
      }
      if (operacion == OperacionMath.resta &&
          (ejercicio.a - trampa == ejercicio.resultado ||
              trampa - ejercicio.b == ejercicio.resultado)) {
        esMala = true;
      }
      if (operacion == OperacionMath.multiplicacion &&
          (trampa * ejercicio.a == ejercicio.resultado ||
              trampa * ejercicio.b == ejercicio.resultado)) {
        esMala = true;
      }
      if (operacion == OperacionMath.division && ejercicio.a != 0 && trampa != 0) {
        if (ejercicio.a / trampa == ejercicio.resultado ||
            trampa / ejercicio.b == ejercicio.resultado) {
          esMala = true;
        }
      }

      if (!esMala && !opciones.contains(trampa)) opciones.add(trampa);
    }
    opciones.shuffle(_random);

    return ProblemaDosPiedras(
      ejercicio: ejercicio,
      operacion: operacion,
      objetivo: ejercicio.resultado.toString(),
      simboloOperacion: simboloOperacion(operacion),
      opciones: opciones,
    );
  }

  /// Genera un problema tipo "hueco" con la incógnita variable.
  static ProblemaHueco generarProblemaHueco({
    required OperacionMath operacion,
    required int leccionId,
    int numOpciones = 4,
  }) {
    final ejercicio = _obtenerEjercicioBase(operacion, leccionId);

    // Para multiplicación, varía según el módulo activo
    final TipoIncognita incognita;
    if (operacion == OperacionMath.multiplicacion) {
      final modulo = ProgresoService.tablaActiva(leccionId);
      incognita = _incognitaMultiplicacion(modulo);
    } else {
      final int rnd = _random.nextInt(3);
      incognita = rnd == 0
          ? TipoIncognita.a
          : rnd == 1
              ? TipoIncognita.b
              : TipoIncognita.resultado;
    }

    String correcta = '';
    List<String> opciones = [];

    if (incognita == TipoIncognita.operacion) {
      correcta = simboloOperacion(operacion);
      opciones = ['+', '-', '×', '÷'];
    } else {
      final int valorCorrecto =
          incognita == TipoIncognita.a ? ejercicio.a :
          incognita == TipoIncognita.b ? ejercicio.b : ejercicio.resultado;
      correcta = valorCorrecto.toString();
      opciones.add(correcta);

      while (opciones.length < numOpciones) {
        final variacion = _random.nextInt(10) + 1;
        int trampa = _random.nextBool()
            ? valorCorrecto + variacion
            : valorCorrecto - variacion;
        if (trampa < 0 && valorCorrecto >= 0) trampa = valorCorrecto + variacion;
        final strTrampa = trampa.toString();
        if (!opciones.contains(strTrampa)) opciones.add(strTrampa);
      }
    }
    opciones.shuffle(_random);

    return ProblemaHueco(
      ejercicio: ejercicio,
      operacion: operacion,
      incognita: incognita,
      opciones: opciones,
      respuestaCorrecta: correcta,
    );
  }

  /// Genera N pares pregunta/resultado para la mecánica de emparejar.
  static ProblemaEmparejar generarEmparejar({
    required OperacionMath operacion,
    required int leccionId,
    int numPares = 5,
  }) {
    final ejers = <EjercicioModelo>[];
    final usados = <int>{};
    final repo = _repoParaOperacion(operacion, leccionId);
    final disponibles = List<EjercicioModelo>.from(repo)..shuffle(_random);

    for (final ej in disponibles) {
      if (ejers.length >= numPares) break;
      if (usados.add(ej.id)) ejers.add(ej);
    }

    final s = simboloOperacion(operacion);
    final resultados = ejers.map((e) => '${e.resultado}').toList()
      ..shuffle(_random);

    return ProblemaEmparejar(
      expresiones: ejers.map((e) => '${e.a} $s ${e.b}').toList(),
      resultados: resultados,
    );
  }

  /// Genera un problema específico para fracciones.
  static ProblemaFraccion generarProblemaFraccion({
    required int leccionId,
  }) {
    final ejercicio = _obtenerEjercicioBase(OperacionMath.fraccion, leccionId);
    String tipoLeccion = 'basico';
    List<String> opciones = [];
    String respuestaCorrecta = '';
    int? a2;
    int? b2;

    int localId = ((leccionId - 1) % 5) + 1;

    if (localId == 1 || localId == 2) {
      tipoLeccion = 'basico';
      respuestaCorrecta = '${ejercicio.a}/${ejercicio.b}';
      opciones.add(respuestaCorrecta);
      
      while (opciones.length < 4) {
        int dA = _random.nextInt(3) - 1; // -1, 0, 1
        int dB = _random.nextInt(3) - 1; 
        int tA = ejercicio.a + dA;
        int tB = ejercicio.b + dB;
        if (tA <= 0) tA = 1;
        if (tB <= 1) tB = 2; // Denominador > 1
        if (tA == ejercicio.a && tB == ejercicio.b) continue;
        
        String tF = '$tA/$tB';
        if (!opciones.contains(tF)) opciones.add(tF);
      }
      opciones.shuffle(_random);
    } else if (localId == 3) { // Equivalentes
      tipoLeccion = 'equivalentes'; // a/b = ?/?
      int mult = _random.nextInt(3) + 2; // multiplicar por 2, 3 o 4
      respuestaCorrecta = '${ejercicio.a * mult}/${ejercicio.b * mult}';
      opciones.add(respuestaCorrecta);
      
      while (opciones.length < 4) {
        int m = _random.nextInt(4) + 2;
        int errA = (ejercicio.a * m) + (_random.nextBool() ? 1 : -1);
        int errB = ejercicio.b * m;
        if (errA <= 0) errA = 1;
        
        String tF = '$errA/$errB';
        if (!opciones.contains(tF)) opciones.add(tF);
      }
      opciones.shuffle(_random);
    } else if (localId == 4) { // Comparar
      tipoLeccion = 'comparar';
      bool ganaA = ejercicio.resultado == 1;
      
      // Generar otra fracción que cumpla o no. 
      // Si la a/b es 1/2 (0.5), y ganaA es true, generamos una menor (ej. 1/3 = 0.33)
      // Si ganaA es false, generamos una mayor (ej. 2/3 = 0.66)
      
      double val1 = ejercicio.a / ejercicio.b;
      
      do {
        a2 = _random.nextInt(9) + 1;
        b2 = _random.nextInt(9) + 2;
        double val2 = a2 / b2;
        
        if (ganaA && val1 > val2) break; // val1 es mayor, correcto
        if (!ganaA && val1 < val2) break; // val1 es menor, correcto
      } while (true);
      
      respuestaCorrecta = ganaA ? '${ejercicio.a}/${ejercicio.b}' : '$a2/$b2';
    } else if (localId == 5) { // Suma
      tipoLeccion = 'suma';
      a2 = _random.nextInt(5) + 1;
      b2 = ejercicio.b; // Mismo denominador
      
      respuestaCorrecta = '${ejercicio.a + a2}/${ejercicio.b}';
    }

    return ProblemaFraccion(
      ejercicio: ejercicio,
      tipoLeccion: tipoLeccion,
      opciones: opciones,
      respuestaCorrecta: respuestaCorrecta,
      a2: a2,
      b2: b2,
    );
  }

  static List<EjercicioModelo> _repoParaOperacion(
      OperacionMath operacion, int leccionId) {
    switch (operacion) {
      case OperacionMath.suma:
        final lista = DatosEstaticos.suma[leccionId] ?? DatosEstaticos.suma[1]!;
        return lista.map((e) {
          int a = e.a;
          int b = e.b;
          while (a + b > 999 || a > 999 || b > 999) {
            a = max(1, a ~/ 2);
            b = max(1, b ~/ 2);
          }
          if (a != e.a || b != e.b) return e.copyWith(a: a, b: b, resultado: a + b);
          return e;
        }).toList();
      case OperacionMath.resta:
        return DatosEstaticos.resta[leccionId] ?? DatosEstaticos.resta[1]!;
      case OperacionMath.multiplicacion:
        return DatosEstaticos.multiplicacion[leccionId] ??
            DatosEstaticos.multiplicacion[1]!;
      case OperacionMath.division:
        return DatosEstaticos.division[leccionId] ?? DatosEstaticos.division[1]!;
      case OperacionMath.fraccion:
        return DatosEstaticos.fracciones[leccionId] ?? DatosEstaticos.fracciones[1]!;
    }
  }

  // ── SÍMBOLO ──────────────────────────────────────────────
  static String simboloOperacion(OperacionMath op) {
    switch (op) {
      case OperacionMath.suma:           return '+';
      case OperacionMath.resta:          return '-';
      case OperacionMath.multiplicacion: return '×';
      case OperacionMath.division:       return '÷';
      case OperacionMath.fraccion:       return '/';
    }
  }

  // ── GENERACIÓN ADAPTATIVA POR DEBILIDADES ─────────────────
  // Consulta Firestore para obtener las debilidades del alumno.
  // Si hay debilidades claras, el 60% de las veces fuerza un ejercicio
  // del tipo donde más falla. El 40% restante es ejercicio normal.
  static Future<ProblemaGenerado> generarProblemaAdaptativo({
    required OperacionMath operacion,
    required int leccionId,
    int numOpciones = 4,
  }) async {
    // Obtener debilidades del usuario desde Firestore
    final debilidades = await debilidadesFirestore.obtenerDebilidades();

    // Si hay alguna debilidad registrada y el destino aleatorio lo indica (60%)
    final bool usarDebilidad = debilidades.isNotEmpty && _random.nextDouble() < 0.6;

    if (usarDebilidad) {
      // La debilidad con más errores ya viene primero (ordenada en el repo)
      final peorDebilidad = debilidades.first;

      // Extraer la operación de la clave (ej. '+_Suma' → '+')
      final partes = peorDebilidad.idOperacion.split('_');
      final simbolo = partes.isNotEmpty ? partes.first : '+';

      // Mapear el símbolo a OperacionMath
      final OperacionMath opDebilidad;
      switch (simbolo) {
        case '-':  opDebilidad = OperacionMath.resta;          break;
        case 'x':  opDebilidad = OperacionMath.multiplicacion; break;
        case '/':  opDebilidad = OperacionMath.division;       break;
        default:   opDebilidad = OperacionMath.suma;           break;
      }

      // Generar ejercicio con la operación de la debilidad
      return generarProblema(
        operacion: opDebilidad,
        leccionId: leccionId,
        numOpciones: numOpciones,
      );
    }

    // Generación normal sin sesgo
    return generarProblema(
      operacion: operacion,
      leccionId: leccionId,
      numOpciones: numOpciones,
    );
  }
}
