import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../entidades/perfil_usuario.dart';
import '../repositorio_perfil.dart';

class PerfilLocal implements RepositorioPerfil {
  static const String _clavePerfil = 'user_profile';

  @override
  Future<PerfilUsuario?> cargar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_clavePerfil);
      if (jsonString == null) return null;

      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return PerfilUsuario.desdeJson(jsonMap);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> guardar(PerfilUsuario perfil) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(perfil.aJson());
      await prefs.setString(_clavePerfil, jsonString);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> actualizarProgreso({
    required int nivelMaximo,
    required String curso,
    List<int>? leccionesCompletadas,
  }) async {
    final perfil = await cargar();
    if (perfil == null) return false;

    final nuevosNiveles = Map<String, int>.from(perfil.nivelesMaximosPorCurso);
    nuevosNiveles[curso] = nivelMaximo;

    // Fill previous lessons
    Map<String, List<int>> nuevasLecciones = Map<String, List<int>>.from(perfil.leccionesCompletadasPorCurso);
    List<int> completadas = nuevasLecciones[curso] ?? [];
    if (leccionesCompletadas != null) {
      for (var l in leccionesCompletadas) {
        if (!completadas.contains(l)) {
          completadas.add(l);
        }
      }
    }
    for(int i = 1; i < nivelMaximo; i++){
      if(!completadas.contains(i)){
        completadas.add(i);
      }
    }
    nuevasLecciones[curso] = completadas;

    Map<int, String> leccionesLegacy = Map<int, String>.from(perfil.leccionesCompletadas);
    if(curso == 'Suma'){
      for(int i = 1; i < nivelMaximo; i++){
        leccionesLegacy[i] = "completed";
      }
      if (leccionesCompletadas != null) {
        for (var l in leccionesCompletadas) {
          leccionesLegacy[l] = "completed";
        }
      }
    }

    final perfilActualizado = perfil.copiarCon(
      nivelesMaximosPorCurso: nuevosNiveles,
      leccionesCompletadasPorCurso: nuevasLecciones,
      leccionesCompletadas: curso == 'Suma' ? leccionesLegacy : perfil.leccionesCompletadas,
    );

    return await guardar(perfilActualizado);
  }

  @override
  Future<bool> existeUsuario() async {
    final perfil = await cargar();
    return perfil != null;
  }
}
