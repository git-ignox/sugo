// MODELO DE ERROR MATEMÁTICO

class ErrorMatematico {
  final int a;
  final int b;
  final String operacion;
  final String respuestaUsuario;
  final int resultadoEsperado;
  final String tipoError;
  final DateTime fecha;

  ErrorMatematico({
    required this.a,
    required this.b,
    required this.operacion,
    required this.respuestaUsuario,
    required this.resultadoEsperado,
    required this.tipoError,
    required this.fecha,
  });

  Map<String, dynamic> aJson() {
    return {
      'a': a,
      'b': b,
      'operacion': operacion,
      'respuestaUsuario': respuestaUsuario,
      'resultadoEsperado': resultadoEsperado,
      'tipoError': tipoError,
      'fecha': fecha.toIso8601String(),
    };
  }

  factory ErrorMatematico.desdeJson(Map<String, dynamic> json) {
    return ErrorMatematico(
      a: json['a'] as int,
      b: json['b'] as int,
      operacion: json['operacion'] as String,
      respuestaUsuario: json['respuestaUsuario'] as String,
      resultadoEsperado: json['resultadoEsperado'] as int,
      tipoError: json['tipoError'] as String,
      fecha: DateTime.parse(json['fecha'] as String),
    );
  }
}
