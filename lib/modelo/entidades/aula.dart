// Representa un aula virtual dentro de la aplicación.
// Un profesor crea un aula con un código único; los alumnos se unen con ese código.
class Aula {
  final String id;           // ID del documento en Firestore (generado automáticamente)
  final String codigo;       // Código de 6 letras/números para unirse
  final String idProfesor;   // UID de Firebase del profesor dueño del aula
  final String nombre;       // Nombre descriptivo del aula (ej. "Matemáticas 3° A")
  final List<String> alumnos; // Lista de UIDs de alumnos unidos al aula

  Aula({
    required this.id,
    required this.codigo,
    required this.idProfesor,
    required this.nombre,
    List<String>? alumnos,
  }) : alumnos = alumnos ?? [];

  Map<String, dynamic> aJson() {
    return {
      'id': id,
      'codigo': codigo,
      'idProfesor': idProfesor,
      'nombre': nombre,
      'alumnos': alumnos,
    };
  }

  factory Aula.desdeJson(Map<String, dynamic> json) {
    return Aula(
      id: json['id'] as String? ?? '',
      codigo: json['codigo'] as String? ?? '',
      idProfesor: json['idProfesor'] as String? ?? '',
      nombre: json['nombre'] as String? ?? 'Sin nombre',
      alumnos: List<String>.from(json['alumnos'] as List? ?? []),
    );
  }
}
