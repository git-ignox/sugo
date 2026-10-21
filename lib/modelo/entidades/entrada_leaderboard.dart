// Entidad que representa la entrada de un alumno en el leaderboard de un aula.
class EntradaLeaderboard {
  final String uid;
  final String nombre;
  final int puntos;
  final bool activo; // true si el alumno está en sesión activa ahora

  const EntradaLeaderboard({
    required this.uid,
    required this.nombre,
    required this.puntos,
    this.activo = false,
  });

  /// Construye una EntradaLeaderboard desde un nodo RTDB.
  factory EntradaLeaderboard.desdeRtdb(String uid, Map<dynamic, dynamic> data) {
    return EntradaLeaderboard(
      uid: uid,
      nombre: data['nombre'] as String? ?? 'Alumno',
      puntos: (data['puntos'] as num?)?.toInt() ?? 0,
      activo: data['activo'] as bool? ?? false,
    );
  }

  Map<String, dynamic> aJson() => {
        'nombre': nombre,
        'puntos': puntos,
        'activo': activo,
      };
}
