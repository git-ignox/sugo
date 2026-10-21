import '../../core/constantes_app.dart';

enum TipoEjercicio { 
  completar, 
  opcionMultiple, 
  emparejar, 
  razonamientoMatematico, 
  respuestaAbierta 
}

class Ejercicio {
  final int id;
  // Campos originales aritmética
  final int a;
  final int b;
  final int resultado;
  final bool esOpcionMultiple;
  final String operacion;
  final bool esFraccion;
  
  // Nuevos campos
  final TipoEjercicio tipo;
  final String? enunciado;
  final String? respuestaTexto;
  final int tiempoLimiteSegundos;

  const Ejercicio({
    required this.id,
    required this.a,
    required this.b,
    required this.resultado,
    this.esOpcionMultiple = false,
    this.operacion = '+',
    this.esFraccion = false,
    this.tipo = TipoEjercicio.completar,
    this.enunciado,
    this.respuestaTexto,
    this.tiempoLimiteSegundos = 0, // 0 = sin límite
  });

  void validarOperandos() {
    assert(
      a <= kMaxOperando && b <= kMaxOperando,
      'Operandos no pueden superar $kMaxOperando (5 dígitos): a=$a  b=$b',
    );
  }

  // Utilidad pura para validar respuestas abiertas sin IA
  bool validarRespuestaAbierta(String respuestaUsuario) {
    if (respuestaTexto == null) return false;

    // 1. Normalización básica (minúsculas y trim)
    String expected = respuestaTexto!.toLowerCase().trim();
    String actual = respuestaUsuario.toLowerCase().trim();

    // 2. Quitar tildes
    const conTilde = 'áéíóúüñ';
    const sinTilde = 'aeiouun';
    for (int i = 0; i < conTilde.length; i++) {
      expected = expected.replaceAll(conTilde[i], sinTilde[i]);
      actual = actual.replaceAll(conTilde[i], sinTilde[i]);
    }

    // 3. Quitar espacios intermedios dobles
    expected = expected.replaceAll(RegExp(r'\s+'), ' ');
    actual = actual.replaceAll(RegExp(r'\s+'), ' ');

    if (expected == actual) return true;

    // 4. Intentar parsear a número si la validación estricta falló (ej. '10.0' vs '10')
    final numExpected = num.tryParse(expected);
    final numActual = num.tryParse(actual);
    if (numExpected != null && numActual != null) {
      return numExpected == numActual;
    }

    return false;
  }

  Ejercicio copyWith({
    int? id,
    int? a,
    int? b,
    int? resultado,
    bool? esOpcionMultiple,
    String? operacion,
    bool? esFraccion,
    TipoEjercicio? tipo,
    String? enunciado,
    String? respuestaTexto,
    int? tiempoLimiteSegundos,
  }) {
    return Ejercicio(
      id: id ?? this.id,
      a: a ?? this.a,
      b: b ?? this.b,
      resultado: resultado ?? this.resultado,
      esOpcionMultiple: esOpcionMultiple ?? this.esOpcionMultiple,
      operacion: operacion ?? this.operacion,
      esFraccion: esFraccion ?? this.esFraccion,
      tipo: tipo ?? this.tipo,
      enunciado: enunciado ?? this.enunciado,
      respuestaTexto: respuestaTexto ?? this.respuestaTexto,
      tiempoLimiteSegundos: tiempoLimiteSegundos ?? this.tiempoLimiteSegundos,
    );
  }

  factory Ejercicio.fromJson(Map<String, dynamic> json) {
    return Ejercicio(
      id: json['id'] as int? ?? 0,
      a: json['a'] as int? ?? 0,
      b: json['b'] as int? ?? 0,
      resultado: json['resultado'] as int? ?? 0,
      esOpcionMultiple: json['esOpcionMultiple'] as bool? ?? false,
      operacion: json['operacion'] as String? ?? '+',
      esFraccion: json['esFraccion'] as bool? ?? false,
      tipo: TipoEjercicio.values.firstWhere(
        (e) => e.toString() == 'TipoEjercicio.${json['tipo']}',
        orElse: () => TipoEjercicio.completar,
      ),
      enunciado: json['enunciado'] as String?,
      respuestaTexto: json['respuestaTexto'] as String?,
      tiempoLimiteSegundos: json['tiempoLimiteSegundos'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'a': a,
      'b': b,
      'resultado': resultado,
      'esOpcionMultiple': esOpcionMultiple,
      'operacion': operacion,
      'esFraccion': esFraccion,
      'tipo': tipo.name,
      if (enunciado != null) 'enunciado': enunciado,
      if (respuestaTexto != null) 'respuestaTexto': respuestaTexto,
      'tiempoLimiteSegundos': tiempoLimiteSegundos,
    };
  }

  bool esValido() {
    if (tipo == TipoEjercicio.razonamientoMatematico || tipo == TipoEjercicio.respuestaAbierta) {
      return (enunciado != null && enunciado!.trim().isNotEmpty) &&
             (respuestaTexto != null && respuestaTexto!.trim().isNotEmpty);
    } else {
      return operacion.trim().isNotEmpty;
    }
  }

  Ejercicio limpiarSegunTipo() {
    if (tipo == TipoEjercicio.razonamientoMatematico || tipo == TipoEjercicio.respuestaAbierta) {
      return Ejercicio(
        id: id,
        a: 0,
        b: 0,
        resultado: 0,
        operacion: '',
        esOpcionMultiple: false,
        esFraccion: false,
        tipo: tipo,
        enunciado: enunciado,
        respuestaTexto: respuestaTexto,
        tiempoLimiteSegundos: tiempoLimiteSegundos,
      );
    } else {
      return Ejercicio(
        id: id,
        a: a,
        b: b,
        resultado: resultado,
        operacion: operacion,
        esOpcionMultiple: esOpcionMultiple,
        esFraccion: esFraccion,
        tipo: tipo,
        enunciado: null,
        respuestaTexto: null,
        tiempoLimiteSegundos: tiempoLimiteSegundos,
      );
    }
  }
}
