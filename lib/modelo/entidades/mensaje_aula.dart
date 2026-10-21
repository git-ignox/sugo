import 'package:cloud_firestore/cloud_firestore.dart';

class MensajeAula {
  final String id;
  final String idAula;
  final String contenido;
  final String autorNombre;
  final DateTime fecha;
  final String tipo; // 'mensaje', 'aviso', 'torneo_creado', 'torneo_finalizado', 'torneo_estado'
  final String? titulo;
  final Map<String, dynamic>? datosExtra;

  MensajeAula({
    required this.id,
    required this.idAula,
    required this.contenido,
    required this.autorNombre,
    required this.fecha,
    this.tipo = 'mensaje',
    this.titulo,
    this.datosExtra,
  });

  factory MensajeAula.desdeFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    
    DateTime fechaSegura;
    if (data['fecha'] is Timestamp) {
      fechaSegura = (data['fecha'] as Timestamp).toDate();
    } else {
      fechaSegura = DateTime.now();
    }

    return MensajeAula(
      id: doc.id,
      idAula: data['idAula'] ?? '',
      contenido: data['contenido'] ?? '',
      autorNombre: data['autorNombre'] ?? 'Profesor',
      fecha: fechaSegura,
      tipo: data['tipo'] ?? 'mensaje',
      titulo: data['titulo'] as String?,
      datosExtra: data['datosExtra'] != null
          ? Map<String, dynamic>.from(data['datosExtra'] as Map)
          : null,
    );
  }

  Map<String, dynamic> aFirestore() {
    return {
      'idAula': idAula,
      'contenido': contenido,
      'autorNombre': autorNombre,
      'fecha': FieldValue.serverTimestamp(),
      'tipo': tipo,
      if (titulo != null) 'titulo': titulo,
      if (datosExtra != null) 'datosExtra': datosExtra,
    };
  }
}
