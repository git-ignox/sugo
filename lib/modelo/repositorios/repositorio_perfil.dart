import '../entidades/perfil_usuario.dart';

abstract class RepositorioPerfil {
  Future<PerfilUsuario?> cargar();
  Future<bool> guardar(PerfilUsuario perfil);
  Future<bool> actualizarProgreso({
    required int nivelMaximo,
    required String curso,
    List<int>? leccionesCompletadas,
  });
  Future<bool> existeUsuario();
}
