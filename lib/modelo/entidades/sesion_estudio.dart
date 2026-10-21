// MODELO DE SESIÓN DE ESTUDIO
class SesionEstudio {
  final DateTime fecha;
  final int calificacion; // 1-10
  final String comentariosIA; // Feedback resumen

  SesionEstudio({
    required this.fecha,
    required this.calificacion,
    this.comentariosIA = '',
  });

// CONVERSIÓN Y SERIALIZACIÓN
  Map<String, dynamic> aJson() {
    return {
      'fecha': fecha.toIso8601String(),
      'calificacion': calificacion,
      'comentariosIA': comentariosIA,
    };
  }

  factory SesionEstudio.desdeJson(Map<String, dynamic> json) {
    return SesionEstudio(
      fecha: DateTime.parse(json['fecha'] as String),
      calificacion: json['calificacion'] as int,
      comentariosIA: json['comentariosIA'] as String? ?? '',
    );
  }
}
