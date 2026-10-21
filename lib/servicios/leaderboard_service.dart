import 'package:firebase_database/firebase_database.dart';
import '../servicios/servicio_auth.dart';
import '../modelo/entidades/entrada_leaderboard.dart';

/// Servicio singleton para el leaderboard en tiempo real usando Firebase RTDB.
/// Ruta en RTDB: /leaderboards/{aulaId}/{uid}
class LeaderboardService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  DatabaseReference _refAula(String aulaId) =>
      _db.ref('leaderboards/$aulaId');

  DatabaseReference _refUsuario(String aulaId, String uid) =>
      _db.ref('leaderboards/$aulaId/$uid');

  // ──────────────────────────────────────────────────────────────
  // Registrar nombre del alumno al entrar al aula (inicializar nodo)
  // ──────────────────────────────────────────────────────────────
  Future<void> inicializarEntrada(String aulaId, String nombre) async {
    final user = servicioAuth.usuarioActual;
    if (user == null) return;

    final ref = _refUsuario(aulaId, user.uid);
    final snapshot = await ref.get();

    if (!snapshot.exists) {
      // Primera vez: crear el nodo con 0 puntos
      await ref.set({
        'nombre': nombre,
        'puntos': 0,
        'activo': true,
      });
    } else {
      // Ya existe: solo marcar como activo
      await ref.update({'activo': true, 'nombre': nombre});
    }
  }

  // ──────────────────────────────────────────────────────────────
  // Registrar puntos ganados (sumar al total existente)
  // ──────────────────────────────────────────────────────────────
  Future<void> registrarPuntos(String aulaId, int puntosSumados) async {
    final user = servicioAuth.usuarioActual;
    if (user == null || puntosSumados <= 0) return;

    final ref = _refUsuario(aulaId, user.uid);
    // Transacción atómica: leer → sumar → escribir (evita race conditions)
    await ref.runTransaction((current) {
      if (current == null) return Transaction.abort();
      final data = Map<String, dynamic>.from(current as Map);
      final puntosActuales = (data['puntos'] as int?) ?? 0;
      data['puntos'] = puntosActuales + puntosSumados;
      return Transaction.success(data);
    });
  }

  // ──────────────────────────────────────────────────────────────
  // Stream del leaderboard: lista ordenada por puntos (desc)
  // ──────────────────────────────────────────────────────────────
  Stream<List<EntradaLeaderboard>> streamLeaderboard(String aulaId) {
    return _refAula(aulaId).onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <EntradaLeaderboard>[];

      final mapa = Map<String, dynamic>.from(data as Map);
      final entradas = mapa.entries.map((e) {
        final uid = e.key;
        final valores = Map<dynamic, dynamic>.from(e.value as Map);
        return EntradaLeaderboard.desdeRtdb(uid, valores);
      }).toList();

      // Ordenar por puntos descendente
      entradas.sort((a, b) => b.puntos.compareTo(a.puntos));
      return entradas;
    });
  }

  // ──────────────────────────────────────────────────────────────
  // Marcar presencia del usuario (activo/inactivo)
  // ──────────────────────────────────────────────────────────────
  Future<void> marcarActivo(String aulaId, bool activo) async {
    final user = servicioAuth.usuarioActual;
    if (user == null) return;
    await _refUsuario(aulaId, user.uid).update({'activo': activo});
  }
}

// Instancia global
final leaderboardService = LeaderboardService();
