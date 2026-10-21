import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../entidades/aula_virtual.dart';
import '../../entidades/mensaje_aula.dart';

class AulasFirestore {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _coleccionAulas = 'aulas';
  final String _coleccionMensajes = 'mensajes_aula';

  // --- AULAS ---

  // Generar un código único
  String _generarCodigo() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rnd = Random();
    return String.fromCharCodes(Iterable.generate(
      6, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));
  }

  // Crear un aula
  Future<String?> crearAula(String nombre, String idProfesor) async {
    try {
      // Validar límite de 10 aulas
      final aulasExistentes = await _db
          .collection(_coleccionAulas)
          .where('idProfesor', isEqualTo: idProfesor)
          .get();

      if (aulasExistentes.docs.length >= 10) {
        return 'LIMITE_ALCANZADO';
      }

      // Asegurar código único
      String codigo;
      bool existe = true;
      do {
        codigo = _generarCodigo();
        final query = await _db.collection(_coleccionAulas).where('codigo', isEqualTo: codigo).get();
        existe = query.docs.isNotEmpty;
      } while (existe);

      final aula = AulaVirtual(
        id: '',
        nombre: nombre,
        codigo: codigo,
        idProfesor: idProfesor,
        estudiantesIds: [],
        fechaCreacion: DateTime.now(),
      );

      await _db.collection(_coleccionAulas).add(aula.aFirestore());
      return 'EXITO';
    } catch (e) {
      print('Error al crear aula: $e');
      return e.toString();
    }
  }

  // Obtener las aulas de un profesor (Stream para tiempo real)
  Stream<List<AulaVirtual>> obtenerAulasProfesor(String idProfesor) {
    return _db
        .collection(_coleccionAulas)
        .where('idProfesor', isEqualTo: idProfesor)
        .snapshots()
        .map((snapshot) {
          final aulas = snapshot.docs.map((doc) => AulaVirtual.desdeFirestore(doc)).toList();
          aulas.sort((a, b) => b.fechaCreacion.compareTo(a.fechaCreacion));
          return aulas;
        });
  }

  // Estudiante: Unirse a un aula
  Future<String> unirseAula(String codigo, String idEstudiante) async {
    try {
      codigo = codigo.toUpperCase().trim();
      
      final query = await _db.collection(_coleccionAulas).where('codigo', isEqualTo: codigo).limit(1).get();
      if (query.docs.isEmpty) {
        return 'CODIGO_INVALIDO';
      }

      final docId = query.docs.first.id;

      // Primero, salir de cualquier otra aula (el estudiante solo puede tener 1)
      final aulasActuales = await _db
          .collection(_coleccionAulas)
          .where('estudiantesIds', arrayContains: idEstudiante)
          .get();

      final batch = _db.batch();
      
      for (var doc in aulasActuales.docs) {
        if (doc.id != docId) {
          batch.update(doc.reference, {
            'estudiantesIds': FieldValue.arrayRemove([idEstudiante])
          });
        }
      }

      // Unirse a la nueva
      batch.update(_db.collection(_coleccionAulas).doc(docId), {
        'estudiantesIds': FieldValue.arrayUnion([idEstudiante])
      });

      await batch.commit();
      return 'EXITO';
    } catch (e) {
      print('Error al unirse al aula: $e');
      return 'ERROR';
    }
  }

  // Estudiante: Obtener su aula (Stream)
  Stream<AulaVirtual?> obtenerAulaEstudiante(String idEstudiante) {
    return _db
        .collection(_coleccionAulas)
        .where('estudiantesIds', arrayContains: idEstudiante)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      return AulaVirtual.desdeFirestore(snapshot.docs.first);
    });
  }

  // --- MENSAJES (CHAT DE AVISOS) ---

  Future<bool> enviarMensaje(String idAula, String contenido, String autorNombre) async {
    try {
      final msj = MensajeAula(
        id: '',
        idAula: idAula,
        contenido: contenido,
        autorNombre: autorNombre,
        fecha: DateTime.now(),
      );
      await _db.collection(_coleccionMensajes).add(msj.aFirestore());
      return true;
    } catch (e) {
      print('Error al enviar mensaje: $e');
      return false;
    }
  }

  Stream<List<MensajeAula>> obtenerMensajesAula(String idAula) {
    return _db
        .collection(_coleccionMensajes)
        .where('idAula', isEqualTo: idAula)
        .snapshots()
        .map((snapshot) {
          final msjs = snapshot.docs.map((doc) => MensajeAula.desdeFirestore(doc)).toList();
          msjs.sort((a, b) => b.fecha.compareTo(a.fecha));
          return msjs;
        });
  }

  /// Publicar aviso de torneo en el muro del aula
  Future<bool> publicarAvisoTorneo(
    String idAula,
    TorneoAula torneo,
    String tipo,
    String autorNombre,
  ) async {
    try {
      final contenido = tipo == 'torneo_creado'
          ? (torneo.descripcion.isNotEmpty ? torneo.descripcion : 'Un nuevo torneo ha comenzado.')
          : 'El torneo "${torneo.nombre}" ha finalizado.';

      final msj = MensajeAula(
        id: '',
        idAula: idAula,
        contenido: contenido,
        autorNombre: autorNombre,
        fecha: DateTime.now(),
        tipo: tipo,
        titulo: torneo.nombre,
        datosExtra: {
          'torneoId': torneo.id,
          'modalidad': torneo.modalidad,
          'ganadores': torneo.ganadores,
        },
      );
      await _db.collection(_coleccionMensajes).add(msj.aFirestore());
      return true;
    } catch (e) {
      print('Error al publicar aviso de torneo: $e');
      return false;
    }
  }

  /// Publicar aviso general del profesor en el muro
  Future<bool> publicarAviso(
    String idAula,
    String titulo,
    String contenido,
    String autorNombre,
  ) async {
    try {
      final msj = MensajeAula(
        id: '',
        idAula: idAula,
        contenido: contenido,
        autorNombre: autorNombre,
        fecha: DateTime.now(),
        tipo: 'aviso',
        titulo: titulo,
      );
      await _db.collection(_coleccionMensajes).add(msj.aFirestore());
      return true;
    } catch (e) {
      print('Error al publicar aviso: $e');
      return false;
    }
  }

  // --- NIVELES (ÁRBOL PERSONALIZADO) ---
  Future<bool> guardarArbolNiveles(String idAula, List<NodoNivelAula> arbol) async {
    try {
      final ref = _db.collection(_coleccionAulas).doc(idAula).collection('arbol_niveles');
      
      final docsActuales = await ref.get();
      final idsNuevos = arbol.map((n) => n.id).toSet();

      final batch = _db.batch();

      // Borrar nodos que fueron eliminados del árbol
      for (var doc in docsActuales.docs) {
        if (!idsNuevos.contains(doc.id)) {
          batch.delete(doc.reference);
        }
      }

      // Guardar / actualizar nodos actuales
      for (var nodo in arbol) {
        batch.set(ref.doc(nodo.id), nodo.aMapa());
      }

      await batch.commit();
      return true;
    } catch (e) {
      print('Error guardando árbol: $e');
      return false;
    }
  }

  Stream<List<NodoNivelAula>> obtenerArbolNiveles(String idAula) {
    return _db.collection(_coleccionAulas).doc(idAula).collection('arbol_niveles')
      .snapshots().map((snap) {
        return snap.docs.map((doc) => NodoNivelAula.desdeMapa(doc.data())).toList();
      });
  }

  // --- TORNEOS ---

  /// Guardar o actualizar un torneo (merge)
  Future<bool> guardarTorneo(String idAula, TorneoAula torneo) async {
    try {
      await _db
          .collection(_coleccionAulas)
          .doc(idAula)
          .collection('torneos')
          .doc(torneo.id)
          .set(torneo.aMapa(), SetOptions(merge: true));
      return true;
    } catch(e) {
      print('Error guardando torneo: $e');
      return false;
    }
  }

  Stream<List<TorneoAula>> obtenerTorneos(String idAula) {
    return _db.collection(_coleccionAulas).doc(idAula).collection('torneos')
      .snapshots().map((snap) {
        return snap.docs.map((doc) => TorneoAula.desdeMapa(doc.data())).toList();
      });
  }

  // --- ESTUDIANTES Y RANKINGS ---

  /// Obtener ranking de alumnos buscando por UID (método recomendado)
  Future<List<Map<String, dynamic>>> obtenerRankingAulaPorUids(List<String> uids) async {
    if (uids.isEmpty) return [];

    try {
      final List<Map<String, dynamic>> ranking = [];

      // Firestore whereIn soporta hasta 10 elementos — dividir en lotes si hace falta
      for (int i = 0; i < uids.length; i += 10) {
        final lote = uids.skip(i).take(10).toList();
        final query = await _db
            .collection('usuarios')
            .where(FieldPath.documentId, whereIn: lote)
            .get();

        for (final doc in query.docs) {
          final data = doc.data();
          final monedas = data['monedas'] as int? ?? 0;
          final gemas = data['gemas'] as int? ?? 0;
          final xpTotal = (monedas * 10) + (gemas * 50);

          final nivelesMaximos = data['nivelesMaximosPorCurso'] as Map<String, dynamic>? ?? {};
          int nivelesCompletados = 0;
          nivelesMaximos.forEach((key, value) {
            nivelesCompletados += (value as num).toInt();
          });

          ranking.add({
            'uid': doc.id,
            'nombre': data['nombreCompleto'] ?? 'Desconocido',
            'xpTotal': xpTotal,
            'nivelesCompletados': nivelesCompletados,
            'idAvatar': data['idAvatar'] ?? 0,
          });
        }
      }

      return ranking;
    } catch (e) {
      print('Error al obtener ranking por UIDs: $e');
      return [];
    }
  }

  /// @deprecated Usar [obtenerRankingAulaPorUids] en su lugar.
  /// Obtener ranking buscando por nombre — puede fallar si los nombres no coinciden exactamente.
  @Deprecated('Usar obtenerRankingAulaPorUids que busca por UID')
  Future<List<Map<String, dynamic>>> obtenerRankingAula(List<String> nombresEstudiantes) async {
    if (nombresEstudiantes.isEmpty) return [];
    
    try {
      // Limitación de Firestore: whereIn solo soporta 10 elementos.
      // Para más, habría que dividir la lista. Aquí asumimos <= 10 por simplicidad del prototipo.
      List<String> lote = nombresEstudiantes.take(10).toList();
      
      final query = await _db.collection('usuarios').where('nombreCompleto', whereIn: lote).get();
      
      List<Map<String, dynamic>> ranking = query.docs.map((doc) {
        final data = doc.data();
        final monedas = data['monedas'] as int? ?? 0;
        final gemas = data['gemas'] as int? ?? 0;
        final xpTotal = (monedas * 10) + (gemas * 50); // Simulación de XP
        
        final nivelesMaximos = data['nivelesMaximosPorCurso'] as Map<String, dynamic>? ?? {};
        int nivelesCompletados = 0;
        nivelesMaximos.forEach((key, value) {
          nivelesCompletados += (value as num).toInt();
        });

        return {
          'nombre': data['nombreCompleto'] ?? 'Desconocido',
          'xpTotal': xpTotal,
          'nivelesCompletados': nivelesCompletados,
          'idAvatar': data['idAvatar'] ?? 0,
        };
      }).toList();

      return ranking;
    } catch (e) {
      print('Error al obtener ranking: $e');
      return [];
    }
  }

}

// Singleton global
final aulasFirestore = AulasFirestore();
