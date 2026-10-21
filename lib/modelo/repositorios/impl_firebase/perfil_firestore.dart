import 'package:cloud_firestore/cloud_firestore.dart';
import '../../entidades/perfil_usuario.dart';
import '../repositorio_perfil.dart';
import '../../../servicios/servicio_auth.dart';

class PerfilFirestore implements RepositorioPerfil {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Referencia al documento del usuario actual
  DocumentReference? get _docUsuario {
    final user = servicioAuth.usuarioActual;
    if (user == null) return null;
    return _firestore.collection('usuarios').doc(user.uid);
  }

  @override
  Future<PerfilUsuario?> cargar() async {
    final docRef = _docUsuario;
    if (docRef == null) return null;

    try {
      final docSnap = await docRef.get();
      if (!docSnap.exists || docSnap.data() == null) return null;

      final data = docSnap.data() as Map<String, dynamic>;
      return PerfilUsuario.desdeJson(data);
    } catch (e) {
      print("Error cargando perfil de Firestore: $e");
      return null;
    }
  }

  @override
  Future<bool> guardar(PerfilUsuario perfil) async {
    final docRef = _docUsuario;
    if (docRef == null) return false;

    try {
      // Usamos SetOptions(merge: true) para no sobrescribir datos que no estemos enviando
      await docRef.set(perfil.aJson(), SetOptions(merge: true));
      return true;
    } catch (e) {
      print("Error guardando perfil en Firestore: $e");
      return false;
    }
  }

  @override
  Future<bool> actualizarProgreso({
    required int nivelMaximo,
    required String curso,
    List<int>? leccionesCompletadas,
  }) async {
    final docRef = _docUsuario;
    if (docRef == null) return false;

    try {
      final updates = <String, dynamic>{
        'nivelesMaximosPorCurso.$curso': nivelMaximo,
      };
      if (leccionesCompletadas != null) {
        updates['leccionesCompletadasPorCurso.$curso'] = leccionesCompletadas;
      }
      await docRef.update(updates);
      return true;
    } catch (e) {
      print("Error actualizando progreso en Firestore: $e");
      return false;
    }
  }

  @override
  Future<bool> existeUsuario() async {
    final docRef = _docUsuario;
    if (docRef == null) return false;

    try {
      final docSnap = await docRef.get();
      return docSnap.exists;
    } catch (e) {
      return false;
    }
  }
}
