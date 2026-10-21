import 'package:cloud_firestore/cloud_firestore.dart';
import 'ejercicio.dart';

class AulaVirtual {
  final String id;
  final String nombre;
  final String codigo;
  final String idProfesor;
  final List<String> estudiantesIds;
  final DateTime fechaCreacion;

  AulaVirtual({
    required this.id,
    required this.nombre,
    required this.codigo,
    required this.idProfesor,
    required this.estudiantesIds,
    required this.fechaCreacion,
  });

  factory AulaVirtual.desdeFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    
    // Evitar TypeError cuando fechaCreacion es un FieldValue local pendiente
    DateTime fecha;
    if (data['fechaCreacion'] is Timestamp) {
      fecha = (data['fechaCreacion'] as Timestamp).toDate();
    } else {
      fecha = DateTime.now();
    }

    return AulaVirtual(
      id: doc.id,
      nombre: data['nombre'] ?? '',
      codigo: data['codigo'] ?? '',
      idProfesor: data['idProfesor'] ?? '',
      estudiantesIds: List<String>.from(data['estudiantesIds'] ?? []),
      fechaCreacion: fecha,
    );
  }

  Map<String, dynamic> aFirestore() {
    return {
      'nombre': nombre,
      'codigo': codigo,
      'idProfesor': idProfesor,
      'estudiantesIds': estudiantesIds,
      'fechaCreacion': FieldValue.serverTimestamp(),
    };
  }
}

class NodoNivelAula {
  final String id;
  final String titulo;
  final String tema;
  final String? parentId; // Para la estructura plana de árbol
  final String tipo; // 'leccion', 'examen'
  final int? iconoCode; // Para almacenar IconData.codePoint
  final int numeroLeccion;
  final List<String>? coloresTemaHex;
  final List<Ejercicio>? ejercicios;

  NodoNivelAula({
    required this.id,
    required this.titulo,
    this.tema = '',
    this.parentId,
    this.tipo = 'leccion',
    this.iconoCode,
    this.numeroLeccion = 1,
    this.coloresTemaHex,
    this.ejercicios,
  });

  factory NodoNivelAula.desdeMapa(Map<String, dynamic> data) {
    return NodoNivelAula(
      id: data['id'] ?? '',
      titulo: data['titulo'] ?? '',
      tema: data['tema'] ?? '',
      parentId: data['parentId'],
      tipo: data['tipo'] ?? 'leccion',
      iconoCode: data['iconoCode'],
      numeroLeccion: data['numeroLeccion'] ?? 1,
      coloresTemaHex: data['coloresTemaHex'] != null 
          ? List<String>.from(data['coloresTemaHex']) 
          : null,
      ejercicios: data['ejercicios'] != null
          ? (data['ejercicios'] as List).map((e) => Ejercicio.fromJson(Map<String, dynamic>.from(e))).toList()
          : null,
    );
  }

  Map<String, dynamic> aMapa() {
    return {
      'id': id,
      'titulo': titulo,
      'tema': tema,
      if (parentId != null) 'parentId': parentId,
      'tipo': tipo,
      if (iconoCode != null) 'iconoCode': iconoCode,
      'numeroLeccion': numeroLeccion,
      if (coloresTemaHex != null) 'coloresTemaHex': coloresTemaHex,
      if (ejercicios != null) 'ejercicios': ejercicios!.map((e) => e.toJson()).toList(),
    };
  }
}

class TorneoAula {
  final String id;
  final String nombre;
  final bool activo;
  final String modalidad; // 'individual' o 'parejas'
  final Map<String, List<String>> equipos; // ID equipo -> Lista de ID estudiantes
  final Map<String, int> puntajes; // ID equipo -> Puntos
  final String estado; // 'activo', 'pausado', 'finalizado'
  final String descripcion;
  final List<String> ganadores;
  final DateTime? fechaCreacion;

  TorneoAula({
    required this.id,
    required this.nombre,
    required this.activo,
    required this.modalidad,
    this.equipos = const {},
    this.puntajes = const {},
    this.estado = 'activo',
    this.descripcion = '',
    this.ganadores = const [],
    this.fechaCreacion,
  });

  factory TorneoAula.desdeMapa(Map<String, dynamic> data) {
    DateTime? fecha;
    if (data['fechaCreacion'] is Timestamp) {
      fecha = (data['fechaCreacion'] as Timestamp).toDate();
    }
    return TorneoAula(
      id: data['id'] ?? '',
      nombre: data['nombre'] ?? '',
      activo: data['activo'] ?? false,
      modalidad: data['modalidad'] ?? 'individual',
      equipos: (data['equipos'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, List<String>.from(v ?? [])),
          ) ??
          {},
      puntajes: (data['puntajes'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as num).toInt()),
          ) ??
          {},
      estado: data['estado'] ?? (data['activo'] == true ? 'activo' : 'finalizado'),
      descripcion: data['descripcion'] ?? '',
      ganadores: List<String>.from(data['ganadores'] ?? []),
      fechaCreacion: fecha,
    );
  }

  Map<String, dynamic> aMapa() {
    return {
      'id': id,
      'nombre': nombre,
      'activo': activo,
      'modalidad': modalidad,
      'equipos': equipos,
      'puntajes': puntajes,
      'estado': estado,
      'descripcion': descripcion,
      'ganadores': ganadores,
    };
  }

  TorneoAula copyWith({
    String? id,
    String? nombre,
    bool? activo,
    String? modalidad,
    Map<String, List<String>>? equipos,
    Map<String, int>? puntajes,
    String? estado,
    String? descripcion,
    List<String>? ganadores,
    DateTime? fechaCreacion,
  }) {
    return TorneoAula(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      activo: activo ?? this.activo,
      modalidad: modalidad ?? this.modalidad,
      equipos: equipos ?? this.equipos,
      puntajes: puntajes ?? this.puntajes,
      estado: estado ?? this.estado,
      descripcion: descripcion ?? this.descripcion,
      ganadores: ganadores ?? this.ganadores,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }
}

/// Clase que representa un estudiante dentro de una aula con sus stats
class EstudianteAula {
  final String uid;
  final String nombreCompleto;
  final int idAvatar;
  final int xpTotal;
  final int nivelesCompletados;

  EstudianteAula({
    required this.uid,
    required this.nombreCompleto,
    this.idAvatar = 0,
    this.xpTotal = 0,
    this.nivelesCompletados = 0,
  });

  factory EstudianteAula.desdeFirestore(String uid, Map<String, dynamic> data) {
    final monedas = data['monedas'] as int? ?? 0;
    final gemas = data['gemas'] as int? ?? 0;
    final xp = (monedas * 10) + (gemas * 50);
    final nivelesMaximos = data['nivelesMaximosPorCurso'] as Map<String, dynamic>? ?? {};
    int niveles = 0;
    nivelesMaximos.forEach((key, value) {
      niveles += (value as num).toInt();
    });
    return EstudianteAula(
      uid: uid,
      nombreCompleto: data['nombreCompleto'] ?? 'Desconocido',
      idAvatar: data['idAvatar'] as int? ?? 0,
      xpTotal: xp,
      nivelesCompletados: niveles,
    );
  }
}
