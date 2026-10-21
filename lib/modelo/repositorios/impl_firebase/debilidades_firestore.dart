import 'package:cloud_firestore/cloud_firestore.dart';
import '../../entidades/debilidad.dart';
import '../../../servicios/servicio_auth.dart';

class DebilidadesFirestore {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Referencia a la subcolección de debilidades del usuario actual
  CollectionReference? get _colDebilidades {
    final user = servicioAuth.usuarioActual;
    if (user == null) return null;
    return _firestore
        .collection('usuarios')
        .doc(user.uid)
        .collection('debilidades');
  }

  // Registrar un error (incrementa contador o crea si no existe)
  Future<bool> registrarError(String idOperacion) async {
    final colRef = _colDebilidades;
    if (colRef == null) return false;

    try {
      final docRef = colRef.doc(idOperacion);
      final docSnap = await docRef.get();

      if (docSnap.exists) {
        // Incrementar errores si ya existe y actualizar fecha
        await docRef.update({
          'cantidadErrores': FieldValue.increment(1),
          'ultimaVez': DateTime.now().toIso8601String(),
        });
      } else {
        // Crear nueva debilidad
        final nuevaDebilidad = Debilidad(idOperacion: idOperacion);
        await docRef.set(nuevaDebilidad.aJson());
      }
      return true;
    } catch (e) {
      print("Error registrando debilidad en Firestore: $e");
      return false;
    }
  }

  // Obtener todas las debilidades del usuario, ordenadas por mayor cantidad de errores
  Future<List<Debilidad>> obtenerDebilidades() async {
    final colRef = _colDebilidades;
    if (colRef == null) return [];

    try {
      final querySnapshot = await colRef.orderBy('cantidadErrores', descending: true).get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Debilidad.desdeJson(data);
      }).toList();
    } catch (e) {
      print("Error obteniendo debilidades de Firestore: $e");
      return [];
    }
  }
}

// Instancia global simple para uso rápido
final debilidadesFirestore = DebilidadesFirestore();
