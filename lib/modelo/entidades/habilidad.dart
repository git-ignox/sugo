// MODELO DE HABILIDAD COGNITIVA
class Habilidad {
  final String id; // e.g., "suma_1_digito", "resta_llevando"
  final double fuerza; // 0.0 a 1.0 (1.0 = Masterizado)
  final DateTime ultimaPractica;
  final Map<String, int> historialErrores; // Tipo de error -> Cantidad

  Habilidad({
    required this.id,
    this.fuerza = 0.0,
    required this.ultimaPractica,
    Map<String, int>? historialErrores,
  }) : historialErrores = historialErrores ?? {};

  // Método copiar con
  Habilidad copiarCon({
    String? id,
    double? fuerza,
    DateTime? ultimaPractica,
    Map<String, int>? historialErrores,
  }) {
    return Habilidad(
      id: id ?? this.id,
      fuerza: fuerza ?? this.fuerza,
      ultimaPractica: ultimaPractica ?? this.ultimaPractica,
      historialErrores: historialErrores ?? Map.from(this.historialErrores),
    );
  }

// CONVERSIÓN Y SERIALIZACIÓN
  Map<String, dynamic> aJson() {
    return {
      'id': id,
      'fuerza': fuerza,
      'ultimaPractica': ultimaPractica.toIso8601String(),
      'historialErrores': historialErrores,
    };
  }

  factory Habilidad.desdeJson(Map<String, dynamic> json) {
    return Habilidad(
      id: json['id'] as String,
      fuerza: (json['fuerza'] as num).toDouble(),
      ultimaPractica: DateTime.parse(json['ultimaPractica'] as String),
      historialErrores: Map<String, int>.from(json['historialErrores'] ?? {}),
    );
  }
}
