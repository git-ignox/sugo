import '../../core/constantes_app.dart';

// ── TIPO DE EJERCICIO ─────────────────────────────────────────
enum TipoEjercicio { completar, opcionMultiple, emparejar }

// ── MODELO DE DATOS ───────────────────────────────────────────
class EjercicioModelo {
  final int id;
  final int a;
  final int b;
  final int resultado;
  final bool esOpcionMultiple;
  final String operacion;
  final bool esFraccion;
  final TipoEjercicio tipo;

  const EjercicioModelo({
    required this.id,
    required this.a,
    required this.b,
    required this.resultado,
    this.esOpcionMultiple = false,
    this.operacion = '+',
    this.esFraccion = false,
    this.tipo = TipoEjercicio.completar,
  });

  /// Valida en tiempo de ejecución que los operandos no excedan 5 dígitos.
  /// Llamar después de generación dinámica (no en datos estáticos).
  void validarOperandos() {
    assert(
      a <= kMaxOperando && b <= kMaxOperando,
      'Operandos no pueden superar $kMaxOperando (5 dígitos): a=$a  b=$b',
    );
  }

  EjercicioModelo copyWith({
    int? id,
    int? a,
    int? b,
    int? resultado,
    bool? esOpcionMultiple,
    String? operacion,
    bool? esFraccion,
    TipoEjercicio? tipo,
  }) {
    return EjercicioModelo(
      id: id ?? this.id,
      a: a ?? this.a,
      b: b ?? this.b,
      resultado: resultado ?? this.resultado,
      esOpcionMultiple: esOpcionMultiple ?? this.esOpcionMultiple,
      operacion: operacion ?? this.operacion,
      esFraccion: esFraccion ?? this.esFraccion,
      tipo: tipo ?? this.tipo,
    );
  }

  factory EjercicioModelo.fromJson(Map<String, dynamic> json) {
    return EjercicioModelo(
      id: json['id'] as int,
      a: json['a'] as int,
      b: json['b'] as int,
      resultado: json['resultado'] as int,
      esOpcionMultiple: json['esOpcionMultiple'] as bool? ?? false,
      operacion: json['operacion'] as String? ?? '+',
      esFraccion: json['esFraccion'] as bool? ?? false,
      tipo: TipoEjercicio.values.firstWhere(
        (e) => e.toString() == 'TipoEjercicio.${json['tipo']}',
        orElse: () => TipoEjercicio.completar,
      ),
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
    };
  }
}


// REPOSITORIO: SUMAS
final Map<int, List<EjercicioModelo>> repositorioEjercicios = {
  1: [
    const EjercicioModelo(
        id: 1, a: 6, b: 1, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 2, a: 8, b: 8, resultado: 16, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 3, a: 5, b: 1, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 4, a: 9, b: 7, resultado: 16, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 5, a: 6, b: 8, resultado: 14, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 6, a: 1, b: 5, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 7, a: 1, b: 9, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 8, a: 6, b: 8, resultado: 14, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 9, a: 1, b: 9, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 10, a: 1, b: 5, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 11, a: 9, b: 4, resultado: 13, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 12, a: 3, b: 6, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 13, a: 1, b: 6, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 14, a: 9, b: 3, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 15, a: 4, b: 8, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 16, a: 6, b: 1, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 17, a: 6, b: 1, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 18, a: 4, b: 1, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 19, a: 3, b: 7, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 20, a: 7, b: 8, resultado: 15, esOpcionMultiple: false),
  ],

  2: [
    const EjercicioModelo(
        id: 21, a: 4, b: 1, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 22, a: 7, b: 1, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 23, a: 4, b: 5, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 24, a: 1, b: 9, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 25, a: 2, b: 7, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 26, a: 7, b: 3, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 27, a: 8, b: 4, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 28, a: 2, b: 2, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 29, a: 7, b: 5, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 30, a: 3, b: 9, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 31, a: 9, b: 7, resultado: 16, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 32, a: 9, b: 1, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 33, a: 1, b: 9, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 34, a: 9, b: 2, resultado: 11, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 35, a: 3, b: 9, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 36, a: 5, b: 7, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 37, a: 6, b: 4, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 38, a: 3, b: 1, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 39, a: 9, b: 3, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 40, a: 4, b: 2, resultado: 6, esOpcionMultiple: false),
  ],

  3: [
    const EjercicioModelo(
        id: 41, a: 2, b: 1, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 42, a: 5, b: 7, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 43, a: 3, b: 9, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 44, a: 6, b: 9, resultado: 15, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 45, a: 8, b: 1, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 46, a: 4, b: 9, resultado: 13, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 47, a: 6, b: 2, resultado: 8, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 48, a: 9, b: 3, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 49, a: 9, b: 9, resultado: 18, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 50, a: 4, b: 2, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 51, a: 8, b: 1, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 52, a: 4, b: 1, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 53, a: 3, b: 6, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 54, a: 7, b: 6, resultado: 13, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 55, a: 2, b: 4, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 56, a: 4, b: 2, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 57, a: 5, b: 4, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 58, a: 2, b: 1, resultado: 3, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 59, a: 3, b: 3, resultado: 6, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 60, a: 6, b: 4, resultado: 10, esOpcionMultiple: false),
  ],

  4: [
    const EjercicioModelo(
        id: 61, a: 7, b: 9, resultado: 16, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 62, a: 3, b: 4, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 63, a: 2, b: 2, resultado: 4, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 64, a: 6, b: 1, resultado: 7, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 65, a: 4, b: 8, resultado: 12, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 66, a: 8, b: 6, resultado: 14, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 67, a: 6, b: 4, resultado: 10, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 68, a: 1, b: 1, resultado: 2, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 69, a: 3, b: 6, resultado: 9, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 70, a: 4, b: 1, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 71, a: 7, b: 6, resultado: 13, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 72, a: 8, b: 9, resultado: 17, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 73, a: 4, b: 1, resultado: 5, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 74, a: 9, b: 6, resultado: 15, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 75, a: 9, b: 6, resultado: 15, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 76, a: 58, b: 96, resultado: 154, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 77, a: 12, b: 65, resultado: 77, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 78, a: 60, b: 12, resultado: 72, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 79, a: 62, b: 41, resultado: 103, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 80, a: 99, b: 99, resultado: 198, esOpcionMultiple: false),
  ],

  5: [
    const EjercicioModelo(
        id: 81, a: 28, b: 15, resultado: 43, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 82, a: 34, b: 62, resultado: 96, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 83, a: 35, b: 35, resultado: 70, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 84, a: 91, b: 51, resultado: 142, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 85, a: 91, b: 95, resultado: 186, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 86, a: 22, b: 52, resultado: 74, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 87, a: 26, b: 64, resultado: 90, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 88, a: 33, b: 96, resultado: 129, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 89, a: 85, b: 53, resultado: 138, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 90, a: 39, b: 99, resultado: 138, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 91, a: 54, b: 65, resultado: 119, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 92, a: 91, b: 55, resultado: 146, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 93, a: 48, b: 30, resultado: 78, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 94, a: 59, b: 50, resultado: 109, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 95, a: 67, b: 28, resultado: 95, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 96, a: 56, b: 44, resultado: 100, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 97, a: 66, b: 90, resultado: 156, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 98, a: 87, b: 10, resultado: 97, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 99, a: 77, b: 49, resultado: 126, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 100, a: 37, b: 17, resultado: 54, esOpcionMultiple: false),
  ],

  6: [
    const EjercicioModelo(
        id: 101, a: 59, b: 23, resultado: 82, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 102, a: 74, b: 34, resultado: 108, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 103, a: 51, b: 24, resultado: 75, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 104, a: 53, b: 10, resultado: 63, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 105, a: 74, b: 58, resultado: 132, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 106, a: 23, b: 46, resultado: 69, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 107, a: 25, b: 46, resultado: 71, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 108, a: 71, b: 93, resultado: 164, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 109, a: 86, b: 65, resultado: 151, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 110, a: 14, b: 91, resultado: 105, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 111, a: 96, b: 61, resultado: 157, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 112, a: 75, b: 96, resultado: 171, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 113, a: 94, b: 70, resultado: 164, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 114, a: 35, b: 22, resultado: 57, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 115, a: 98, b: 49, resultado: 147, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 116, a: 31, b: 78, resultado: 109, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 117, a: 27, b: 72, resultado: 99, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 118, a: 92, b: 94, resultado: 186, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 119, a: 61, b: 82, resultado: 143, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 120, a: 99, b: 26, resultado: 125, esOpcionMultiple: false),
  ],

  7: [
    const EjercicioModelo(
        id: 121, a: 89, b: 13, resultado: 102, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 122, a: 98, b: 51, resultado: 149, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 123, a: 29, b: 90, resultado: 119, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 124, a: 74, b: 74, resultado: 148, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 125, a: 97, b: 27, resultado: 124, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 126, a: 70, b: 98, resultado: 168, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 127, a: 44, b: 47, resultado: 91, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 128, a: 66, b: 55, resultado: 121, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 129, a: 98, b: 98, resultado: 196, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 130, a: 73, b: 64, resultado: 137, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 131, a: 23, b: 84, resultado: 107, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 132, a: 26, b: 26, resultado: 52, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 133, a: 42, b: 18, resultado: 60, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 134, a: 59, b: 32, resultado: 91, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 135, a: 84, b: 71, resultado: 155, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 136, a: 11, b: 23, resultado: 34, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 137, a: 48, b: 84, resultado: 132, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 138, a: 24, b: 24, resultado: 48, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 139, a: 78, b: 55, resultado: 133, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 140, a: 79, b: 24, resultado: 103, esOpcionMultiple: false),
  ],

  8: [
    const EjercicioModelo(
        id: 141, a: 98, b: 14, resultado: 112, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 142, a: 56, b: 84, resultado: 140, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 143, a: 82, b: 44, resultado: 126, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 144, a: 86, b: 29, resultado: 115, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 145, a: 39, b: 23, resultado: 62, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 146, a: 43, b: 95, resultado: 138, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 147, a: 65, b: 49, resultado: 114, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 148, a: 49, b: 48, resultado: 97, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 149, a: 71, b: 48, resultado: 119, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 150, a: 81, b: 81, resultado: 162, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 151, a: 67, b: 26, resultado: 93, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 152, a: 14, b: 51, resultado: 65, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 153, a: 47, b: 56, resultado: 103, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 154, a: 42, b: 43, resultado: 85, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 155, a: 48, b: 81, resultado: 129, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 156, a: 71, b: 30, resultado: 101, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 157, a: 79, b: 79, resultado: 158, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 158, a: 25, b: 90, resultado: 115, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 159, a: 92, b: 89, resultado: 181, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 160, a: 68, b: 20, resultado: 88, esOpcionMultiple: false),
  ],

  9: [
    const EjercicioModelo(
        id: 161, a: 89, b: 89, resultado: 178, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 162, a: 89, b: 67, resultado: 156, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 163, a: 48, b: 45, resultado: 93, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 164, a: 29, b: 10, resultado: 39, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 165, a: 84, b: 36, resultado: 120, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 166, a: 64, b: 30, resultado: 94, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 167, a: 98, b: 52, resultado: 150, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 168, a: 45, b: 42, resultado: 87, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 169, a: 11, b: 71, resultado: 82, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 170, a: 14, b: 20, resultado: 34, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 171, a: 21, b: 26, resultado: 47, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 172, a: 63, b: 60, resultado: 123, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 173, a: 30, b: 24, resultado: 54, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 174, a: 29, b: 65, resultado: 94, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 175, a: 73, b: 45, resultado: 118, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 176, a: 85, b: 57, resultado: 142, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 177, a: 78, b: 31, resultado: 109, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 178, a: 30, b: 45, resultado: 75, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 179, a: 75, b: 38, resultado: 113, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 180, a: 44, b: 15, resultado: 59, esOpcionMultiple: false),
  ],

  10: [
    const EjercicioModelo(
        id: 181, a: 97, b: 53, resultado: 150, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 182, a: 55, b: 13, resultado: 68, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 183, a: 62, b: 56, resultado: 118, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 184, a: 66, b: 33, resultado: 99, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 185, a: 33, b: 83, resultado: 116, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 186, a: 42, b: 81, resultado: 123, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 187, a: 51, b: 51, resultado: 102, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 188, a: 45, b: 55, resultado: 100, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 189, a: 29, b: 25, resultado: 54, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 190, a: 74, b: 37, resultado: 111, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 191, a: 80, b: 47, resultado: 127, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 192, a: 22, b: 19, resultado: 41, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 193, a: 60, b: 43, resultado: 103, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 194, a: 59, b: 46, resultado: 105, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 195, a: 26, b: 19, resultado: 45, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 196, a: 73, b: 49, resultado: 122, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 197, a: 18, b: 20, resultado: 38, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 198, a: 45, b: 40, resultado: 85, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 199, a: 89, b: 30, resultado: 119, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 200, a: 77, b: 90, resultado: 167, esOpcionMultiple: false),
  ],
  // LECCIÓN 11
  11: [
    const EjercicioModelo(
        id: 201, a: 47, b: 77, resultado: 124, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 202, a: 74, b: 59, resultado: 133, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 203, a: 65, b: 78, resultado: 143, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 204, a: 13, b: 13, resultado: 26, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 205, a: 10, b: 12, resultado: 22, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 206, a: 26, b: 77, resultado: 103, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 207, a: 62, b: 82, resultado: 144, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 208, a: 42, b: 58, resultado: 100, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 209, a: 53, b: 96, resultado: 149, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 210, a: 75, b: 60, resultado: 135, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 211, a: 97, b: 19, resultado: 116, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 212, a: 47, b: 39, resultado: 86, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 213, a: 17, b: 27, resultado: 44, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 214, a: 30, b: 61, resultado: 91, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 215, a: 12, b: 92, resultado: 104, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 216, a: 35, b: 10, resultado: 45, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 217, a: 94, b: 98, resultado: 192, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 218, a: 79, b: 66, resultado: 145, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 219, a: 67, b: 84, resultado: 151, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 220, a: 96, b: 28, resultado: 124, esOpcionMultiple: false),
  ],
  // LECCIÓN 12
  12: [
    const EjercicioModelo(
        id: 221, a: 39, b: 59, resultado: 98, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 222, a: 36, b: 62, resultado: 98, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 223, a: 29, b: 29, resultado: 58, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 224, a: 33, b: 44, resultado: 77, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 225, a: 71, b: 15, resultado: 86, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 226, a: 501, b: 289, resultado: 790, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 227, a: 252, b: 974, resultado: 1226, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 228, a: 759, b: 761, resultado: 1520, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 229, a: 334, b: 104, resultado: 438, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 230, a: 321, b: 518, resultado: 839, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 231, a: 322, b: 511, resultado: 833, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 232, a: 164, b: 292, resultado: 456, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 233, a: 821, b: 821, resultado: 1642, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 234, a: 262, b: 262, resultado: 524, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 235, a: 719, b: 626, resultado: 1345, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 236, a: 958, b: 258, resultado: 1216, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 237, a: 128, b: 234, resultado: 362, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 238, a: 830, b: 566, resultado: 1396, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 239, a: 673, b: 665, resultado: 1338, esOpcionMultiple: false),
    const EjercicioModelo(
        id: 240, a: 242, b: 289, resultado: 531, esOpcionMultiple: false),
  ],
  // LECCIÓN 13
  13: [
    const EjercicioModelo(
        id: 241, a: 650, b: 936, resultado: 1586, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 242, a: 467, b: 743, resultado: 1210, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 243, a: 283, b: 665, resultado: 948, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 244, a: 690, b: 307, resultado: 997, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 245, a: 625, b: 528, resultado: 1153, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 246, a: 280, b: 491, resultado: 771, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 247, a: 658, b: 474, resultado: 1132, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 248, a: 744, b: 490, resultado: 1234, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 249, a: 169, b: 299, resultado: 468, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 250, a: 828, b: 503, resultado: 1331, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 251, a: 323, b: 258, resultado: 581, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 252, a: 119, b: 711, resultado: 830, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 253, a: 946, b: 997, resultado: 1943, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 254, a: 234, b: 909, resultado: 1143, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 255, a: 207, b: 907, resultado: 1114, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 256, a: 845, b: 845, resultado: 1690, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 257, a: 194, b: 308, resultado: 502, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 258, a: 455, b: 455, resultado: 910, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 259, a: 948, b: 228, resultado: 1176, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 260, a: 422, b: 806, resultado: 1228, esOpcionMultiple: true),
  ],
  // LECCIÓN 14
  14: [
    const EjercicioModelo(
        id: 261, a: 375, b: 775, resultado: 1150, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 262, a: 288, b: 903, resultado: 1191, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 263, a: 459, b: 733, resultado: 1192, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 264, a: 799, b: 967, resultado: 1766, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 265, a: 774, b: 235, resultado: 1009, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 266, a: 239, b: 318, resultado: 557, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 267, a: 652, b: 750, resultado: 1402, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 268, a: 460, b: 499, resultado: 959, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 269, a: 227, b: 227, resultado: 454, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 270, a: 344, b: 329, resultado: 673, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 271, a: 622, b: 161, resultado: 783, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 272, a: 374, b: 402, resultado: 776, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 273, a: 522, b: 178, resultado: 700, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 274, a: 467, b: 725, resultado: 1192, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 275, a: 496, b: 396, resultado: 892, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 276, a: 962, b: 764, resultado: 1726, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 277, a: 898, b: 108, resultado: 1006, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 278, a: 185, b: 350, resultado: 535, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 279, a: 965, b: 370, resultado: 1335, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 280, a: 403, b: 696, resultado: 1099, esOpcionMultiple: true),
  ],
  // LECCIÓN 15
  15: [
    const EjercicioModelo(
        id: 281, a: 467, b: 312, resultado: 779, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 282, a: 348, b: 871, resultado: 1219, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 283, a: 760, b: 546, resultado: 1306, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 284, a: 562, b: 315, resultado: 877, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 285, a: 533, b: 157, resultado: 690, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 286, a: 400, b: 549, resultado: 949, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 287, a: 263, b: 115, resultado: 378, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 288, a: 443, b: 553, resultado: 996, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 289, a: 106, b: 264, resultado: 370, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 290, a: 638, b: 705, resultado: 1343, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 291, a: 477, b: 800, resultado: 1277, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 292, a: 478, b: 558, resultado: 1036, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 293, a: 564, b: 609, resultado: 1173, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 294, a: 570, b: 347, resultado: 917, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 295, a: 203, b: 901, resultado: 1104, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 296, a: 789, b: 127, resultado: 916, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 297, a: 412, b: 535, resultado: 947, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 298, a: 494, b: 267, resultado: 761, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 299, a: 582, b: 582, resultado: 1164, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 300, a: 896, b: 896, resultado: 1792, esOpcionMultiple: true),
  ],
  // LECCIÓN 16
  16: [
    const EjercicioModelo(
        id: 301, a: 381, b: 822, resultado: 1203, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 302, a: 423, b: 828, resultado: 1251, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 303, a: 920, b: 536, resultado: 1456, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 304, a: 141, b: 141, resultado: 282, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 305, a: 727, b: 163, resultado: 890, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 306, a: 245, b: 671, resultado: 916, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 307, a: 550, b: 107, resultado: 657, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 308, a: 211, b: 873, resultado: 1084, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 309, a: 875, b: 875, resultado: 1750, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 310, a: 793, b: 489, resultado: 1282, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 311, a: 131, b: 762, resultado: 893, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 312, a: 574, b: 369, resultado: 943, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 313, a: 370, b: 838, resultado: 1208, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 314, a: 585, b: 318, resultado: 903, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 315, a: 645, b: 307, resultado: 952, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 316, a: 374, b: 431, resultado: 805, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 317, a: 704, b: 818, resultado: 1522, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 318, a: 405, b: 286, resultado: 691, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 319, a: 817, b: 122, resultado: 939, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 320, a: 927, b: 772, resultado: 1699, esOpcionMultiple: true),
  ],
  // LECCIÓN 17
  17: [
    const EjercicioModelo(
        id: 321, a: 501, b: 860, resultado: 1361, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 322, a: 943, b: 516, resultado: 1459, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 323, a: 317, b: 763, resultado: 1080, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 324, a: 117, b: 361, resultado: 478, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 325, a: 620, b: 710, resultado: 1330, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 326, a: 973, b: 985, resultado: 1958, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 327, a: 574, b: 839, resultado: 1413, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 328, a: 339, b: 749, resultado: 1088, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 329, a: 239, b: 586, resultado: 825, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 330, a: 238, b: 850, resultado: 1088, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 331, a: 308, b: 173, resultado: 481, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 332, a: 498, b: 374, resultado: 872, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 333, a: 956, b: 875, resultado: 1831, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 334, a: 198, b: 920, resultado: 1118, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 335, a: 541, b: 989, resultado: 1530, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 336, a: 987, b: 128, resultado: 1115, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 337, a: 155, b: 307, resultado: 462, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 338, a: 129, b: 280, resultado: 409, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 339, a: 168, b: 168, resultado: 336, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 340, a: 528, b: 637, resultado: 1165, esOpcionMultiple: true),
  ],
  // LECCIÓN 18
  18: [
    const EjercicioModelo(
        id: 341, a: 154, b: 161, resultado: 315, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 342, a: 905, b: 764, resultado: 1669, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 343, a: 933, b: 940, resultado: 1873, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 344, a: 841, b: 337, resultado: 1178, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 345, a: 162, b: 953, resultado: 1115, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 346, a: 239, b: 979, resultado: 1218, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 347, a: 989, b: 512, resultado: 1501, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 348, a: 680, b: 540, resultado: 1220, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 349, a: 624, b: 116, resultado: 740, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 350, a: 134, b: 481, resultado: 615, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 351, a: 206, b: 644, resultado: 850, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 352, a: 572, b: 424, resultado: 996, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 353, a: 645, b: 161, resultado: 806, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 354, a: 840, b: 247, resultado: 1087, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 355, a: 341, b: 341, resultado: 682, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 356, a: 620, b: 840, resultado: 1460, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 357, a: 254, b: 511, resultado: 765, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 358, a: 419, b: 725, resultado: 1144, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 359, a: 975, b: 362, resultado: 1337, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 360, a: 347, b: 186, resultado: 533, esOpcionMultiple: true),
  ],
  // LECCIÓN 19
  19: [
    const EjercicioModelo(
        id: 361, a: 818, b: 643, resultado: 1461, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 362, a: 767, b: 636, resultado: 1403, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 363, a: 423, b: 850, resultado: 1273, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 364, a: 198, b: 897, resultado: 1095, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 365, a: 963, b: 963, resultado: 1926, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 366, a: 938, b: 135, resultado: 1073, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 367, a: 172, b: 219, resultado: 391, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 368, a: 902, b: 902, resultado: 1804, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 369, a: 742, b: 488, resultado: 1230, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 370, a: 460, b: 460, resultado: 920, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 371, a: 376, b: 984, resultado: 1360, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 372, a: 622, b: 457, resultado: 1079, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 373, a: 867, b: 867, resultado: 1734, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 374, a: 634, b: 879, resultado: 1513, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 375, a: 293, b: 541, resultado: 834, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 376, a: 388, b: 299, resultado: 687, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 377, a: 669, b: 248, resultado: 917, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 378, a: 764, b: 764, resultado: 1528, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 379, a: 434, b: 434, resultado: 868, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 380, a: 321, b: 944, resultado: 1265, esOpcionMultiple: true),
  ],
  // LECCIÓN 20
  20: [
    const EjercicioModelo(
        id: 381, a: 382, b: 382, resultado: 764, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 382, a: 411, b: 422, resultado: 833, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 383, a: 699, b: 393, resultado: 1092, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 384, a: 148, b: 343, resultado: 491, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 385, a: 521, b: 167, resultado: 688, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 386, a: 793, b: 792, resultado: 1585, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 387, a: 550, b: 794, resultado: 1344, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 388, a: 554, b: 835, resultado: 1389, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 389, a: 488, b: 212, resultado: 700, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 390, a: 385, b: 929, resultado: 1314, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 391, a: 881, b: 343, resultado: 1224, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 392, a: 489, b: 641, resultado: 1130, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 393, a: 946, b: 519, resultado: 1465, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 394, a: 737, b: 966, resultado: 1703, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 395, a: 678, b: 246, resultado: 924, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 396, a: 850, b: 725, resultado: 1575, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 397, a: 416, b: 227, resultado: 643, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 398, a: 605, b: 132, resultado: 737, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 399, a: 400, b: 442, resultado: 842, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 400, a: 113, b: 370, resultado: 483, esOpcionMultiple: true),
  ],
  // LECCIÓN 21
  21: [
    const EjercicioModelo(
        id: 401, a: 380, b: 918, resultado: 1298, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 402, a: 541, b: 140, resultado: 681, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 403, a: 188, b: 188, resultado: 376, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 404, a: 290, b: 788, resultado: 1078, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 405, a: 170, b: 807, resultado: 977, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 406, a: 475, b: 800, resultado: 1275, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 407, a: 504, b: 557, resultado: 1061, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 408, a: 186, b: 583, resultado: 769, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 409, a: 178, b: 413, resultado: 591, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 410, a: 254, b: 843, resultado: 1097, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 411, a: 553, b: 568, resultado: 1121, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 412, a: 505, b: 447, resultado: 952, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 413, a: 705, b: 180, resultado: 885, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 414, a: 857, b: 471, resultado: 1328, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 415, a: 812, b: 499, resultado: 1311, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 416, a: 856, b: 826, resultado: 1682, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 417, a: 712, b: 217, resultado: 929, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 418, a: 312, b: 312, resultado: 624, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 419, a: 825, b: 472, resultado: 1297, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 420, a: 955, b: 540, resultado: 1495, esOpcionMultiple: true),
  ],
  // LECCIÓN 22
  22: [
    const EjercicioModelo(
        id: 421, a: 532, b: 693, resultado: 1225, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 422, a: 134, b: 824, resultado: 958, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 423, a: 935, b: 197, resultado: 1132, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 424, a: 715, b: 808, resultado: 1523, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 425, a: 460, b: 306, resultado: 766, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 426, a: 2199, b: 2199, resultado: 4398, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 427, a: 3419, b: 5966, resultado: 9385, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 428, a: 2048, b: 9050, resultado: 11098, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 429, a: 6086, b: 4180, resultado: 10266, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 430, a: 9539, b: 6668, resultado: 16207, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 431, a: 4185, b: 7401, resultado: 11586, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 432, a: 9661, b: 9661, resultado: 19322, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 433, a: 9220, b: 6516, resultado: 15736, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 434, a: 7562, b: 4850, resultado: 12412, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 435, a: 8316, b: 8316, resultado: 16632, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 436, a: 3051, b: 2467, resultado: 5518, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 437, a: 2864, b: 2864, resultado: 5728, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 438, a: 7785, b: 7785, resultado: 15570, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 439, a: 2790, b: 2494, resultado: 5284, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 440, a: 7824, b: 4497, resultado: 12321, esOpcionMultiple: true),
  ],
  // LECCIÓN 23
  23: [
    const EjercicioModelo(
        id: 441, a: 2325, b: 7570, resultado: 9895, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 442, a: 6762, b: 3710, resultado: 10472, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 443, a: 8425, b: 1476, resultado: 9901, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 444, a: 3125, b: 6860, resultado: 9985, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 445, a: 2827, b: 8143, resultado: 10970, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 446, a: 6427, b: 6427, resultado: 12854, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 447, a: 6496, b: 4409, resultado: 10905, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 448, a: 6994, b: 5437, resultado: 12431, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 449, a: 2815, b: 9453, resultado: 12268, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 450, a: 1496, b: 8925, resultado: 10421, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 451, a: 3815, b: 7610, resultado: 11425, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 452, a: 1897, b: 3233, resultado: 5130, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 453, a: 3992, b: 8182, resultado: 12174, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 454, a: 9986, b: 7380, resultado: 17366, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 455, a: 4577, b: 1175, resultado: 5752, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 456, a: 4193, b: 8439, resultado: 12632, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 457, a: 6777, b: 4651, resultado: 11428, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 458, a: 2336, b: 5564, resultado: 7900, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 459, a: 9592, b: 7968, resultado: 17560, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 460, a: 6178, b: 8270, resultado: 14448, esOpcionMultiple: true),
  ],
  // LECCIÓN 24
  24: [
    const EjercicioModelo(
        id: 461, a: 6566, b: 3399, resultado: 9965, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 462, a: 5869, b: 7001, resultado: 12870, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 463, a: 6841, b: 6945, resultado: 13786, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 464, a: 8201, b: 9962, resultado: 18163, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 465, a: 8456, b: 1857, resultado: 10313, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 466, a: 2143, b: 1654, resultado: 3797, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 467, a: 6885, b: 6428, resultado: 13313, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 468, a: 2783, b: 3726, resultado: 6509, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 469, a: 2662, b: 2428, resultado: 5090, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 470, a: 7281, b: 3207, resultado: 10488, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 471, a: 9245, b: 2731, resultado: 11976, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 472, a: 7732, b: 7413, resultado: 15145, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 473, a: 3771, b: 2409, resultado: 6180, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 474, a: 4655, b: 9584, resultado: 14239, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 475, a: 9543, b: 3325, resultado: 12868, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 476, a: 9745, b: 2790, resultado: 12535, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 477, a: 4889, b: 3851, resultado: 8740, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 478, a: 2384, b: 2536, resultado: 4920, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 479, a: 8635, b: 9643, resultado: 18278, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 480, a: 6624, b: 5805, resultado: 12429, esOpcionMultiple: true),
  ],
  // LECCIÓN 25
  25: [
    const EjercicioModelo(
        id: 481, a: 7143, b: 8992, resultado: 16135, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 482, a: 6173, b: 9372, resultado: 15545, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 483, a: 1317, b: 5171, resultado: 6488, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 484, a: 6916, b: 9730, resultado: 16646, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 485, a: 4469, b: 5258, resultado: 9727, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 486, a: 2252, b: 6288, resultado: 8540, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 487, a: 9495, b: 4698, resultado: 14193, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 488, a: 6857, b: 6583, resultado: 13440, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 489, a: 8513, b: 8906, resultado: 17419, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 490, a: 4196, b: 2426, resultado: 6622, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 491, a: 3508, b: 4813, resultado: 8321, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 492, a: 6883, b: 7488, resultado: 14371, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 493, a: 7223, b: 7223, resultado: 14446, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 494, a: 1726, b: 9670, resultado: 11396, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 495, a: 8338, b: 1193, resultado: 9531, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 496, a: 1778, b: 6320, resultado: 8098, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 497, a: 8033, b: 5182, resultado: 13215, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 498, a: 3213, b: 2327, resultado: 5540, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 499, a: 3664, b: 3636, resultado: 7300, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 500, a: 4323, b: 7596, resultado: 11919, esOpcionMultiple: true),
  ],
  // LECCIÓN 26
  26: [
    const EjercicioModelo(
        id: 501, a: 3777, b: 8681, resultado: 12458, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 502, a: 4017, b: 2787, resultado: 6804, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 503, a: 1454, b: 4397, resultado: 5851, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 504, a: 4796, b: 6457, resultado: 11253, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 505, a: 8302, b: 4563, resultado: 12865, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 506, a: 5584, b: 9782, resultado: 15366, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 507, a: 5810, b: 4595, resultado: 10405, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 508, a: 6742, b: 9790, resultado: 16532, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 509, a: 1856, b: 9013, resultado: 10869, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 510, a: 4604, b: 5574, resultado: 10178, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 511, a: 5011, b: 7951, resultado: 12962, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 512, a: 7582, b: 7162, resultado: 14744, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 513, a: 8622, b: 6020, resultado: 14642, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 514, a: 1815, b: 1970, resultado: 3785, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 515, a: 7754, b: 1867, resultado: 9621, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 516, a: 4391, b: 6339, resultado: 10730, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 517, a: 5066, b: 5066, resultado: 10132, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 518, a: 3914, b: 7998, resultado: 11912, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 519, a: 5779, b: 3611, resultado: 9390, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 520, a: 9914, b: 4299, resultado: 14213, esOpcionMultiple: true),
  ],
  // LECCIÓN 27
  27: [
    const EjercicioModelo(
        id: 521, a: 7378, b: 8527, resultado: 15905, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 522, a: 6371, b: 8385, resultado: 14756, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 523, a: 3391, b: 5119, resultado: 8510, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 524, a: 4637, b: 1573, resultado: 6210, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 525, a: 4419, b: 9254, resultado: 13673, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 526, a: 9120, b: 8870, resultado: 17990, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 527, a: 1227, b: 4001, resultado: 5228, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 528, a: 6301, b: 4058, resultado: 10359, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 529, a: 4261, b: 3321, resultado: 7582, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 530, a: 4400, b: 1222, resultado: 5622, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 531, a: 7015, b: 4878, resultado: 11893, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 532, a: 1197, b: 1179, resultado: 2376, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 533, a: 6388, b: 4258, resultado: 10646, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 534, a: 8067, b: 5950, resultado: 14017, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 535, a: 5244, b: 9816, resultado: 15060, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 536, a: 1766, b: 6577, resultado: 8343, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 537, a: 6312, b: 3516, resultado: 9828, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 538, a: 1253, b: 5303, resultado: 6556, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 539, a: 3794, b: 6998, resultado: 10792, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 540, a: 3294, b: 7935, resultado: 11229, esOpcionMultiple: true),
  ],
  // LECCIÓN 28
  28: [
    const EjercicioModelo(
        id: 541, a: 2650, b: 4173, resultado: 6823, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 542, a: 1811, b: 1811, resultado: 3622, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 543, a: 2925, b: 2032, resultado: 4957, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 544, a: 2543, b: 1990, resultado: 4533, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 545, a: 8895, b: 5866, resultado: 14761, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 546, a: 7394, b: 5248, resultado: 12642, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 547, a: 4907, b: 3302, resultado: 8209, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 548, a: 9375, b: 9375, resultado: 18750, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 549, a: 2082, b: 7095, resultado: 9177, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 550, a: 5772, b: 8685, resultado: 14457, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 551, a: 5161, b: 3216, resultado: 8377, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 552, a: 9705, b: 4459, resultado: 14164, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 553, a: 9715, b: 4392, resultado: 14107, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 554, a: 8436, b: 8436, resultado: 16872, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 555, a: 3679, b: 6483, resultado: 10162, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 556, a: 8690, b: 8201, resultado: 16891, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 557, a: 3691, b: 6197, resultado: 9888, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 558, a: 6537, b: 8298, resultado: 14835, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 559, a: 1875, b: 9378, resultado: 11253, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 560, a: 3156, b: 5281, resultado: 8437, esOpcionMultiple: true),
  ],
  // LECCIÓN 29
  29: [
    const EjercicioModelo(
        id: 561, a: 4236, b: 3411, resultado: 7647, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 562, a: 4005, b: 3820, resultado: 7825, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 563, a: 7217, b: 8553, resultado: 15770, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 564, a: 8956, b: 7356, resultado: 16312, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 565, a: 8350, b: 9689, resultado: 18039, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 566, a: 8935, b: 4172, resultado: 13107, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 567, a: 5300, b: 6482, resultado: 11782, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 568, a: 7306, b: 3213, resultado: 10519, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 569, a: 8913, b: 8021, resultado: 16934, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 570, a: 9495, b: 8998, resultado: 18493, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 571, a: 5273, b: 3379, resultado: 8652, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 572, a: 6042, b: 5490, resultado: 11532, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 573, a: 6555, b: 2951, resultado: 9506, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 574, a: 4641, b: 3146, resultado: 7787, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 575, a: 7976, b: 7955, resultado: 15931, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 576, a: 4556, b: 8738, resultado: 13294, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 577, a: 2575, b: 4778, resultado: 7353, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 578, a: 5321, b: 1167, resultado: 6488, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 579, a: 8935, b: 7711, resultado: 16646, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 580, a: 6536, b: 2925, resultado: 9461, esOpcionMultiple: true),
  ],
  // LECCIÓN 30
  30: [
    const EjercicioModelo(
        id: 581, a: 4502, b: 8396, resultado: 12898, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 582, a: 6320, b: 2494, resultado: 8814, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 583, a: 5460, b: 8061, resultado: 13521, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 584, a: 4149, b: 9432, resultado: 13581, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 585, a: 9064, b: 9532, resultado: 18596, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 586, a: 9957, b: 3306, resultado: 13263, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 587, a: 5664, b: 4398, resultado: 10062, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 588, a: 8029, b: 1493, resultado: 9522, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 589, a: 5526, b: 1922, resultado: 7448, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 590, a: 5118, b: 5472, resultado: 10590, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 591, a: 4584, b: 4584, resultado: 9168, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 592, a: 8991, b: 8991, resultado: 17982, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 593, a: 7528, b: 3968, resultado: 11496, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 594, a: 4980, b: 8713, resultado: 13693, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 595, a: 7407, b: 9859, resultado: 17266, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 596, a: 5700, b: 7267, resultado: 12967, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 597, a: 6595, b: 7018, resultado: 13613, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 598, a: 9731, b: 1507, resultado: 11238, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 599, a: 1013, b: 1794, resultado: 2807, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 600, a: 9746, b: 9746, resultado: 19492, esOpcionMultiple: true),
  ],
  // LECCIÓN 31
  31: [
    const EjercicioModelo(
        id: 601, a: 6439, b: 5041, resultado: 11480, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 602, a: 8371, b: 3010, resultado: 11381, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 603, a: 5743, b: 5743, resultado: 11486, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 604, a: 9979, b: 2551, resultado: 12530, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 605, a: 2857, b: 2857, resultado: 5714, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 606, a: 4065, b: 5410, resultado: 9475, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 607, a: 8587, b: 7131, resultado: 15718, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 608, a: 4797, b: 8598, resultado: 13395, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 609, a: 6445, b: 4747, resultado: 11192, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 610, a: 5497, b: 3513, resultado: 9010, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 611, a: 1241, b: 4161, resultado: 5402, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 612, a: 6434, b: 6434, resultado: 12868, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 613, a: 2910, b: 9021, resultado: 11931, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 614, a: 3953, b: 1989, resultado: 5942, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 615, a: 3115, b: 8814, resultado: 11929, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 616, a: 3673, b: 7145, resultado: 10818, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 617, a: 8507, b: 4389, resultado: 12896, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 618, a: 6834, b: 8373, resultado: 15207, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 619, a: 8989, b: 6477, resultado: 15466, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 620, a: 2778, b: 6759, resultado: 9537, esOpcionMultiple: true),
  ],
  // LECCIÓN 32
  32: [
    const EjercicioModelo(
        id: 621, a: 5295, b: 9224, resultado: 14519, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 622, a: 3738, b: 1230, resultado: 4968, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 623, a: 2040, b: 8013, resultado: 10053, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 624, a: 6798, b: 7577, resultado: 14375, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 625, a: 7772, b: 1187, resultado: 8959, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 626, a: 44100, b: 44100, resultado: 88200, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 627, a: 34566, b: 91537, resultado: 126103, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 628, a: 47940, b: 47940, resultado: 95880, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 629, a: 83517, b: 13823, resultado: 97340, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 630, a: 24763, b: 27918, resultado: 52681, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 631, a: 87225, b: 51795, resultado: 139020, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 632, a: 74532, b: 29673, resultado: 104205, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 633, a: 76800, b: 32844, resultado: 109644, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 634, a: 25410, b: 17449, resultado: 42859, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 635, a: 32106, b: 70104, resultado: 102210, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 636, a: 49107, b: 62255, resultado: 111362, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 637, a: 50548, b: 44461, resultado: 95009, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 638, a: 25649, b: 98857, resultado: 124506, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 639, a: 83891, b: 97870, resultado: 181761, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 640, a: 11328, b: 54558, resultado: 65886, esOpcionMultiple: true),
  ],
  // LECCIÓN 33
  33: [
    const EjercicioModelo(
        id: 641, a: 42136, b: 32171, resultado: 74307, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 642, a: 91238, b: 91238, resultado: 182476, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 643, a: 96349, b: 31417, resultado: 127766, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 644, a: 55005, b: 79956, resultado: 134961, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 645, a: 54340, b: 38144, resultado: 92484, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 646, a: 11239, b: 90572, resultado: 101811, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 647, a: 93631, b: 80700, resultado: 174331, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 648, a: 26969, b: 96548, resultado: 123517, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 649, a: 70415, b: 19371, resultado: 89786, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 650, a: 48650, b: 40478, resultado: 89128, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 651, a: 77534, b: 70434, resultado: 147968, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 652, a: 62299, b: 83856, resultado: 146155, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 653, a: 15094, b: 51065, resultado: 66159, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 654, a: 81529, b: 21337, resultado: 102866, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 655, a: 43366, b: 14374, resultado: 57740, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 656, a: 98140, b: 78622, resultado: 176762, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 657, a: 15831, b: 40921, resultado: 56752, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 658, a: 36194, b: 89585, resultado: 125779, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 659, a: 29284, b: 19917, resultado: 49201, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 660, a: 24873, b: 43977, resultado: 68850, esOpcionMultiple: true),
  ],
  // LECCIÓN 34
  34: [
    const EjercicioModelo(
        id: 661, a: 13337, b: 65398, resultado: 78735, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 662, a: 32720, b: 46608, resultado: 79328, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 663, a: 95686, b: 84609, resultado: 180295, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 664, a: 79329, b: 51635, resultado: 130964, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 665, a: 68748, b: 17512, resultado: 86260, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 666, a: 71719, b: 72202, resultado: 143921, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 667, a: 55164, b: 83307, resultado: 138471, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 668, a: 15193, b: 13678, resultado: 28871, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 669, a: 14574, b: 29209, resultado: 43783, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 670, a: 26358, b: 41803, resultado: 68161, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 671, a: 52841, b: 56870, resultado: 109711, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 672, a: 60740, b: 49415, resultado: 110155, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 673, a: 39034, b: 39034, resultado: 78068, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 674, a: 66229, b: 28203, resultado: 94432, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 675, a: 48957, b: 17394, resultado: 66351, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 676, a: 11452, b: 12696, resultado: 24148, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 677, a: 78431, b: 78431, resultado: 156862, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 678, a: 72969, b: 21780, resultado: 94749, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 679, a: 15294, b: 76173, resultado: 91467, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 680, a: 99516, b: 78300, resultado: 177816, esOpcionMultiple: true),
  ],
  // LECCIÓN 35
  35: [
    const EjercicioModelo(
        id: 681, a: 61242, b: 73851, resultado: 135093, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 682, a: 32987, b: 32987, resultado: 65974, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 683, a: 89417, b: 65802, resultado: 155219, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 684, a: 80557, b: 71292, resultado: 151849, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 685, a: 73858, b: 81411, resultado: 155269, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 686, a: 91755, b: 42166, resultado: 133921, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 687, a: 68283, b: 65331, resultado: 133614, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 688, a: 59076, b: 59076, resultado: 118152, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 689, a: 66128, b: 57446, resultado: 123574, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 690, a: 97938, b: 83830, resultado: 181768, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 691, a: 59295, b: 31423, resultado: 90718, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 692, a: 97140, b: 59568, resultado: 156708, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 693, a: 81144, b: 51273, resultado: 132417, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 694, a: 15971, b: 19914, resultado: 35885, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 695, a: 83632, b: 83099, resultado: 166731, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 696, a: 38576, b: 56915, resultado: 95491, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 697, a: 15139, b: 48036, resultado: 63175, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 698, a: 42689, b: 79139, resultado: 121828, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 699, a: 45684, b: 11397, resultado: 57081, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 700, a: 51273, b: 10278, resultado: 61551, esOpcionMultiple: true),
  ],
  // LECCIÓN 36
  36: [
    const EjercicioModelo(
        id: 701, a: 88072, b: 99756, resultado: 187828, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 702, a: 90140, b: 25374, resultado: 115514, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 703, a: 86461, b: 33546, resultado: 120007, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 704, a: 79674, b: 61401, resultado: 141075, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 705, a: 39840, b: 48125, resultado: 87965, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 706, a: 62751, b: 10407, resultado: 73158, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 707, a: 96655, b: 46707, resultado: 143362, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 708, a: 16675, b: 68169, resultado: 84844, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 709, a: 36593, b: 52921, resultado: 89514, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 710, a: 25571, b: 76232, resultado: 101803, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 711, a: 36013, b: 25009, resultado: 61022, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 712, a: 24858, b: 13891, resultado: 38749, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 713, a: 25705, b: 58402, resultado: 84107, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 714, a: 99804, b: 22897, resultado: 122701, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 715, a: 77511, b: 78300, resultado: 155811, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 716, a: 64239, b: 89239, resultado: 153478, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 717, a: 25471, b: 87130, resultado: 112601, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 718, a: 50849, b: 60261, resultado: 111110, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 719, a: 93171, b: 93171, resultado: 186342, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 720, a: 17099, b: 69548, resultado: 86647, esOpcionMultiple: true),
  ],
  // LECCIÓN 37
  37: [
    const EjercicioModelo(
        id: 721, a: 84672, b: 74230, resultado: 158902, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 722, a: 34855, b: 18296, resultado: 53151, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 723, a: 84475, b: 31759, resultado: 116234, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 724, a: 14175, b: 21714, resultado: 35889, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 725, a: 93384, b: 89683, resultado: 183067, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 726, a: 23211, b: 21747, resultado: 44958, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 727, a: 89795, b: 46396, resultado: 136191, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 728, a: 13703, b: 59770, resultado: 73473, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 729, a: 98942, b: 60402, resultado: 159344, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 730, a: 15990, b: 95504, resultado: 111494, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 731, a: 62120, b: 17103, resultado: 79223, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 732, a: 71015, b: 69466, resultado: 140481, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 733, a: 27269, b: 27269, resultado: 54538, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 734, a: 12048, b: 88313, resultado: 100361, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 735, a: 99476, b: 78933, resultado: 178409, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 736, a: 70490, b: 13642, resultado: 84132, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 737, a: 76949, b: 87745, resultado: 164694, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 738, a: 72496, b: 80138, resultado: 152634, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 739, a: 58009, b: 57641, resultado: 115650, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 740, a: 15209, b: 85397, resultado: 100606, esOpcionMultiple: true),
  ],
  // LECCIÓN 38
  38: [
    const EjercicioModelo(
        id: 741, a: 65091, b: 35674, resultado: 100765, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 742, a: 33694, b: 26658, resultado: 60352, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 743, a: 60007, b: 70520, resultado: 130527, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 744, a: 91321, b: 41554, resultado: 132875, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 745, a: 91993, b: 81254, resultado: 173247, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 746, a: 88297, b: 28214, resultado: 116511, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 747, a: 37895, b: 99375, resultado: 137270, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 748, a: 36774, b: 89134, resultado: 125908, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 749, a: 43208, b: 96596, resultado: 139804, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 750, a: 99604, b: 84100, resultado: 183704, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 751, a: 18083, b: 10526, resultado: 28609, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 752, a: 67358, b: 43845, resultado: 111203, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 753, a: 92548, b: 93389, resultado: 185937, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 754, a: 96647, b: 60439, resultado: 157086, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 755, a: 71395, b: 43585, resultado: 114980, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 756, a: 20767, b: 78793, resultado: 99560, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 757, a: 38446, b: 57322, resultado: 95768, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 758, a: 48380, b: 19657, resultado: 68037, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 759, a: 97698, b: 91055, resultado: 188753, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 760, a: 10797, b: 28589, resultado: 39386, esOpcionMultiple: true),
  ],
  // LECCIÓN 39
  39: [
    const EjercicioModelo(
        id: 761, a: 75136, b: 47986, resultado: 123122, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 762, a: 82320, b: 71273, resultado: 153593, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 763, a: 45308, b: 40669, resultado: 85977, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 764, a: 27548, b: 26103, resultado: 53651, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 765, a: 97073, b: 78607, resultado: 175680, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 766, a: 71427, b: 22449, resultado: 93876, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 767, a: 99492, b: 24033, resultado: 123525, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 768, a: 92278, b: 92278, resultado: 184556, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 769, a: 33286, b: 30784, resultado: 64070, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 770, a: 33403, b: 46167, resultado: 79570, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 771, a: 54912, b: 53976, resultado: 108888, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 772, a: 25074, b: 29142, resultado: 54216, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 773, a: 60855, b: 40984, resultado: 101839, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 774, a: 49836, b: 95823, resultado: 145659, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 775, a: 46491, b: 25377, resultado: 71868, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 776, a: 42850, b: 92484, resultado: 135334, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 777, a: 16742, b: 15703, resultado: 32445, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 778, a: 88749, b: 88749, resultado: 177498, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 779, a: 58875, b: 62522, resultado: 121397, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 780, a: 74474, b: 74474, resultado: 148948, esOpcionMultiple: true),
  ],
  // LECCIÓN 40
  40: [
    const EjercicioModelo(
        id: 781, a: 76199, b: 76199, resultado: 152398, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 782, a: 64776, b: 18837, resultado: 83613, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 783, a: 77070, b: 32673, resultado: 109743, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 784, a: 68228, b: 83621, resultado: 151849, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 785, a: 24833, b: 40755, resultado: 65588, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 786, a: 14464, b: 48914, resultado: 63378, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 787, a: 63576, b: 92009, resultado: 155585, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 788, a: 43261, b: 36402, resultado: 79663, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 789, a: 97566, b: 40304, resultado: 137870, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 790, a: 83181, b: 78545, resultado: 161726, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 791, a: 15010, b: 82992, resultado: 98002, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 792, a: 16280, b: 13945, resultado: 30225, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 793, a: 70727, b: 70727, resultado: 141454, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 794, a: 10798, b: 95946, resultado: 106744, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 795, a: 73093, b: 97509, resultado: 170602, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 796, a: 58880, b: 43270, resultado: 102150, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 797, a: 41888, b: 41888, resultado: 83776, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 798, a: 93537, b: 24308, resultado: 117845, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 799, a: 15932, b: 15932, resultado: 31864, esOpcionMultiple: true),
    const EjercicioModelo(
        id: 800, a: 42881, b: 70533, resultado: 113414, esOpcionMultiple: true),
  ],
  // LECCIÓN 41
  41: [
    const EjercicioModelo(
        id: 801,
        a: 523197,
        b: 134316,
        resultado: 657513,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 802,
        a: 286736,
        b: 982017,
        resultado: 1268753,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 803,
        a: 227301,
        b: 948029,
        resultado: 1175330,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 804,
        a: 473193,
        b: 473193,
        resultado: 946386,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 805,
        a: 801567,
        b: 115434,
        resultado: 917001,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 806,
        a: 674776,
        b: 557046,
        resultado: 1231822,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 807,
        a: 100797,
        b: 358374,
        resultado: 459171,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 808,
        a: 650167,
        b: 294979,
        resultado: 945146,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 809,
        a: 383681,
        b: 591336,
        resultado: 975017,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 810,
        a: 125287,
        b: 197780,
        resultado: 323067,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 811,
        a: 781192,
        b: 148822,
        resultado: 930014,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 812,
        a: 829274,
        b: 214527,
        resultado: 1043801,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 813,
        a: 524376,
        b: 253365,
        resultado: 777741,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 814,
        a: 452507,
        b: 862963,
        resultado: 1315470,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 815,
        a: 474794,
        b: 536403,
        resultado: 1011197,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 816,
        a: 923399,
        b: 834705,
        resultado: 1758104,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 817,
        a: 781636,
        b: 727521,
        resultado: 1509157,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 818,
        a: 760012,
        b: 625596,
        resultado: 1385608,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 819,
        a: 651096,
        b: 738403,
        resultado: 1389499,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 820,
        a: 795195,
        b: 340909,
        resultado: 1136104,
        esOpcionMultiple: true),
  ],
  // LECCIÓN 42
  42: [
    const EjercicioModelo(
        id: 821,
        a: 123344,
        b: 123344,
        resultado: 246688,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 822,
        a: 744093,
        b: 442356,
        resultado: 1186449,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 823,
        a: 497541,
        b: 180250,
        resultado: 677791,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 824,
        a: 648303,
        b: 303373,
        resultado: 951676,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 825,
        a: 988186,
        b: 801095,
        resultado: 1789281,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 826,
        a: 890367,
        b: 732138,
        resultado: 1622505,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 827,
        a: 421498,
        b: 769073,
        resultado: 1190571,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 828,
        a: 556855,
        b: 624073,
        resultado: 1180928,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 829,
        a: 533880,
        b: 108225,
        resultado: 642105,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 830,
        a: 248579,
        b: 187966,
        resultado: 436545,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 831,
        a: 911832,
        b: 911832,
        resultado: 1823664,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 832,
        a: 518449,
        b: 169349,
        resultado: 687798,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 833,
        a: 683572,
        b: 335426,
        resultado: 1018998,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 834,
        a: 894125,
        b: 437582,
        resultado: 1331707,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 835,
        a: 813110,
        b: 858414,
        resultado: 1671524,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 836,
        a: 493963,
        b: 481891,
        resultado: 975854,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 837,
        a: 706006,
        b: 878136,
        resultado: 1584142,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 838,
        a: 799880,
        b: 443948,
        resultado: 1243828,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 839,
        a: 533257,
        b: 226496,
        resultado: 759753,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 840,
        a: 481886,
        b: 736728,
        resultado: 1218614,
        esOpcionMultiple: true),
  ],
  // LECCIÓN 43
  43: [
    const EjercicioModelo(
        id: 841,
        a: 582572,
        b: 496876,
        resultado: 1079448,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 842,
        a: 477016,
        b: 477016,
        resultado: 954032,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 843,
        a: 327199,
        b: 327199,
        resultado: 654398,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 844,
        a: 313885,
        b: 379117,
        resultado: 693002,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 845,
        a: 321057,
        b: 415899,
        resultado: 736956,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 846,
        a: 324959,
        b: 776992,
        resultado: 1101951,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 847,
        a: 329282,
        b: 776115,
        resultado: 1105397,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 848,
        a: 961146,
        b: 961146,
        resultado: 1922292,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 849,
        a: 830155,
        b: 431294,
        resultado: 1261449,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 850,
        a: 259194,
        b: 374019,
        resultado: 633213,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 851,
        a: 383197,
        b: 908250,
        resultado: 1291447,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 852,
        a: 351013,
        b: 523990,
        resultado: 875003,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 853,
        a: 279893,
        b: 353559,
        resultado: 633452,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 854,
        a: 694311,
        b: 195688,
        resultado: 889999,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 855,
        a: 160963,
        b: 901686,
        resultado: 1062649,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 856,
        a: 739994,
        b: 780469,
        resultado: 1520463,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 857,
        a: 383552,
        b: 937257,
        resultado: 1320809,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 858,
        a: 159909,
        b: 788568,
        resultado: 948477,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 859,
        a: 846353,
        b: 180985,
        resultado: 1027338,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 860,
        a: 927600,
        b: 827906,
        resultado: 1755506,
        esOpcionMultiple: true),
  ],
  // LECCIÓN 44
  44: [
    const EjercicioModelo(
        id: 861,
        a: 212741,
        b: 686636,
        resultado: 899377,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 862,
        a: 610064,
        b: 757410,
        resultado: 1367474,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 863,
        a: 910500,
        b: 910500,
        resultado: 1821000,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 864,
        a: 394157,
        b: 183299,
        resultado: 577456,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 865,
        a: 915051,
        b: 556439,
        resultado: 1471490,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 866,
        a: 106759,
        b: 970899,
        resultado: 1077658,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 867,
        a: 315842,
        b: 343966,
        resultado: 659808,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 868,
        a: 562082,
        b: 592220,
        resultado: 1154302,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 869,
        a: 582966,
        b: 812658,
        resultado: 1395624,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 870,
        a: 571453,
        b: 155008,
        resultado: 726461,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 871,
        a: 219180,
        b: 637758,
        resultado: 856938,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 872,
        a: 635866,
        b: 868340,
        resultado: 1504206,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 873,
        a: 116300,
        b: 749500,
        resultado: 865800,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 874,
        a: 147806,
        b: 545755,
        resultado: 693561,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 875,
        a: 217507,
        b: 725147,
        resultado: 942654,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 876,
        a: 457679,
        b: 510530,
        resultado: 968209,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 877,
        a: 951472,
        b: 171683,
        resultado: 1123155,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 878,
        a: 513012,
        b: 168714,
        resultado: 681726,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 879,
        a: 880163,
        b: 820039,
        resultado: 1700202,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 880,
        a: 345360,
        b: 439663,
        resultado: 785023,
        esOpcionMultiple: true),
  ],
  // LECCIÓN 45
  45: [
    const EjercicioModelo(
        id: 881,
        a: 918019,
        b: 430732,
        resultado: 1348751,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 882,
        a: 780534,
        b: 780534,
        resultado: 1561068,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 883,
        a: 389882,
        b: 468890,
        resultado: 858772,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 884,
        a: 294836,
        b: 294836,
        resultado: 589672,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 885,
        a: 898187,
        b: 569946,
        resultado: 1468133,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 886,
        a: 240084,
        b: 791722,
        resultado: 1031806,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 887,
        a: 524659,
        b: 589902,
        resultado: 1114561,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 888,
        a: 149267,
        b: 651764,
        resultado: 801031,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 889,
        a: 630131,
        b: 904660,
        resultado: 1534791,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 890,
        a: 367934,
        b: 519804,
        resultado: 887738,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 891,
        a: 712104,
        b: 715581,
        resultado: 1427685,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 892,
        a: 790531,
        b: 268859,
        resultado: 1059390,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 893,
        a: 158223,
        b: 938627,
        resultado: 1096850,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 894,
        a: 171540,
        b: 795511,
        resultado: 967051,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 895,
        a: 880834,
        b: 337379,
        resultado: 1218213,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 896,
        a: 190663,
        b: 437540,
        resultado: 628203,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 897,
        a: 362163,
        b: 184438,
        resultado: 546601,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 898,
        a: 670115,
        b: 767275,
        resultado: 1437390,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 899,
        a: 418320,
        b: 535215,
        resultado: 953535,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 900,
        a: 176109,
        b: 722199,
        resultado: 898308,
        esOpcionMultiple: true),
  ],
  // LECCIÓN 46
  46: [
    const EjercicioModelo(
        id: 901,
        a: 298621,
        b: 962403,
        resultado: 1261024,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 902,
        a: 399094,
        b: 614533,
        resultado: 1013627,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 903,
        a: 671129,
        b: 671129,
        resultado: 1342258,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 904,
        a: 828469,
        b: 261476,
        resultado: 1089945,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 905,
        a: 235672,
        b: 235672,
        resultado: 471344,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 906,
        a: 939293,
        b: 936666,
        resultado: 1875959,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 907,
        a: 162107,
        b: 205482,
        resultado: 367589,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 908,
        a: 241163,
        b: 241163,
        resultado: 482326,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 909,
        a: 835969,
        b: 684243,
        resultado: 1520212,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 910,
        a: 987833,
        b: 479041,
        resultado: 1466874,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 911,
        a: 434530,
        b: 754982,
        resultado: 1189512,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 912,
        a: 188624,
        b: 887563,
        resultado: 1076187,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 913,
        a: 623484,
        b: 223634,
        resultado: 847118,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 914,
        a: 784380,
        b: 784380,
        resultado: 1568760,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 915,
        a: 306992,
        b: 452542,
        resultado: 759534,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 916,
        a: 749434,
        b: 876018,
        resultado: 1625452,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 917,
        a: 556064,
        b: 881024,
        resultado: 1437088,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 918,
        a: 765419,
        b: 720113,
        resultado: 1485532,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 919,
        a: 737041,
        b: 872531,
        resultado: 1609572,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 920,
        a: 148396,
        b: 509024,
        resultado: 657420,
        esOpcionMultiple: true),
  ],
  // LECCIÓN 47
  47: [
    const EjercicioModelo(
        id: 921,
        a: 697189,
        b: 985536,
        resultado: 1682725,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 922,
        a: 103765,
        b: 880050,
        resultado: 983815,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 923,
        a: 734767,
        b: 336058,
        resultado: 1070825,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 924,
        a: 590524,
        b: 932479,
        resultado: 1523003,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 925,
        a: 240382,
        b: 722585,
        resultado: 962967,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 926,
        a: 524439,
        b: 250523,
        resultado: 774962,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 927,
        a: 739097,
        b: 503185,
        resultado: 1242282,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 928,
        a: 360534,
        b: 181595,
        resultado: 542129,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 929,
        a: 889751,
        b: 560504,
        resultado: 1450255,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 930,
        a: 797848,
        b: 243893,
        resultado: 1041741,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 931,
        a: 690472,
        b: 692799,
        resultado: 1383271,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 932,
        a: 255169,
        b: 616258,
        resultado: 871427,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 933,
        a: 853202,
        b: 853202,
        resultado: 1706404,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 934,
        a: 119160,
        b: 272491,
        resultado: 391651,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 935,
        a: 494937,
        b: 986637,
        resultado: 1481574,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 936,
        a: 168385,
        b: 540416,
        resultado: 708801,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 937,
        a: 447140,
        b: 860560,
        resultado: 1307700,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 938,
        a: 576953,
        b: 999681,
        resultado: 1576634,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 939,
        a: 253031,
        b: 387516,
        resultado: 640547,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 940,
        a: 794494,
        b: 585159,
        resultado: 1379653,
        esOpcionMultiple: true),
  ],
  // LECCIÓN 48
  48: [
    const EjercicioModelo(
        id: 941,
        a: 155595,
        b: 155595,
        resultado: 311190,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 942,
        a: 158324,
        b: 130100,
        resultado: 288424,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 943,
        a: 750070,
        b: 527714,
        resultado: 1277784,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 944,
        a: 810617,
        b: 478687,
        resultado: 1289304,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 945,
        a: 477099,
        b: 723479,
        resultado: 1200578,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 946,
        a: 862511,
        b: 129822,
        resultado: 992333,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 947,
        a: 374515,
        b: 790790,
        resultado: 1165305,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 948,
        a: 970291,
        b: 479998,
        resultado: 1450289,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 949,
        a: 134230,
        b: 573060,
        resultado: 707290,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 950,
        a: 221906,
        b: 292595,
        resultado: 514501,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 951,
        a: 621963,
        b: 621963,
        resultado: 1243926,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 952,
        a: 524761,
        b: 259786,
        resultado: 784547,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 953,
        a: 921562,
        b: 954628,
        resultado: 1876190,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 954,
        a: 461890,
        b: 275993,
        resultado: 737883,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 955,
        a: 594591,
        b: 585111,
        resultado: 1179702,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 956,
        a: 189331,
        b: 736088,
        resultado: 925419,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 957,
        a: 923592,
        b: 725291,
        resultado: 1648883,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 958,
        a: 384899,
        b: 136612,
        resultado: 521511,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 959,
        a: 966938,
        b: 966938,
        resultado: 1933876,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 960,
        a: 655812,
        b: 993661,
        resultado: 1649473,
        esOpcionMultiple: true),
  ],
  // LECCIÓN 49
  49: [
    const EjercicioModelo(
        id: 961,
        a: 319250,
        b: 436293,
        resultado: 755543,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 962,
        a: 948511,
        b: 911776,
        resultado: 1860287,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 963,
        a: 211987,
        b: 731338,
        resultado: 943325,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 964,
        a: 113632,
        b: 135963,
        resultado: 249595,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 965,
        a: 788923,
        b: 342108,
        resultado: 1131031,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 966,
        a: 248805,
        b: 248805,
        resultado: 497610,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 967,
        a: 230655,
        b: 252972,
        resultado: 483627,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 968,
        a: 152674,
        b: 486434,
        resultado: 639108,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 969,
        a: 277827,
        b: 729603,
        resultado: 1007430,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 970,
        a: 452968,
        b: 444235,
        resultado: 897203,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 971,
        a: 328885,
        b: 571795,
        resultado: 900680,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 972,
        a: 198301,
        b: 198301,
        resultado: 396602,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 973,
        a: 171536,
        b: 171536,
        resultado: 343072,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 974,
        a: 112512,
        b: 108834,
        resultado: 221346,
        esOpcionMultiple: true),
    const EjercicioModelo(
        id: 975,
        a: 115357,
        b: 691502,
        resultado: 806859,
        esOpcionMultiple: true),
  ],
};

// FUNCIONES AUXILIARES
List<EjercicioModelo> obtenerEjerciciosPorLeccion(int numeroLeccion) {
  return repositorioEjercicios[numeroLeccion] ?? [];
}
