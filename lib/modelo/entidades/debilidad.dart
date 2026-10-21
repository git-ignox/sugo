class Debilidad {
  final String idOperacion; // Ejemplo: 'Suma_Llevando', 'Resta_Simple'
  final int cantidadErrores;
  final DateTime ultimaVez;

  Debilidad({
    required this.idOperacion,
    this.cantidadErrores = 1,
    DateTime? ultimaVez,
  }) : ultimaVez = ultimaVez ?? DateTime.now();

  Map<String, dynamic> aJson() {
    return {
      'idOperacion': idOperacion,
      'cantidadErrores': cantidadErrores,
      'ultimaVez': ultimaVez.toIso8601String(),
    };
  }

  factory Debilidad.desdeJson(Map<String, dynamic> json) {
    return Debilidad(
      idOperacion: json['idOperacion'] as String,
      cantidadErrores: json['cantidadErrores'] as int? ?? 0,
      ultimaVez: json['ultimaVez'] != null 
          ? DateTime.parse(json['ultimaVez']) 
          : DateTime.now(),
    );
  }
}
